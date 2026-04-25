const std = @import("std");

pub const Shock = struct {
    name: []const u8 = "shock",
    income_loss_percent: f64 = 0,
    one_time_cost: f64 = 0,
    monthly_cost_increase: f64 = 0,
    months: f64 = 1,
};

pub const HouseholdInput = struct {
    monthly_income: f64 = 5200,
    income_reliability: f64 = 0.88,
    fixed_costs: f64 = 2450,
    debt_payments: f64 = 650,
    debt_balance: f64 = 16500,
    emergency_fund: f64 = 3200,
    variable_spending: f64 = 1400,
    variable_volatility: f64 = 0.35,
    flexible_cut_capacity: f64 = 550,
    liquid_assets: f64 = 4200,
    other_assets: f64 = 25000,
    liabilities: f64 = 18500,
    reserve_borrowing_capacity: f64 = 1500,
    tempting_cash: f64 = 900,
    buffer_horizon_months: f64 = 6,
    shocks: []Shock = &.{},
};

pub const DamageResult = struct {
    name: []const u8,
    gm_after: f64,
    months_to_recover: f64,
    status: []const u8,
};

pub const Analysis = struct {
    displacement: f64,
    buoyancy: f64,
    center_of_gravity: f64,
    metacenter: f64,
    gm: f64,
    gm_score: f64,
    classification: []const u8,
    righting_moment: f64,
    monthly_surplus: f64,
    emergency_months: f64,
    free_surface_penalty: f64,
    load_line_fixed_limit: f64,
    ballast_needed: f64,
    debt_trim: f64,
    income_volatility_trim: f64,
    capsize_angle: f64,
    net_worth: f64,
    recommendations: []const []const u8,
    warnings: []const []const u8,
    damage: []DamageResult,
    righting_curve: []CurvePoint,
};

pub const CurvePoint = struct { shock_percent: f64, righting_moment: f64, stable: bool };

fn clamp(x: f64, lo: f64, hi: f64) f64 {
    if (x < lo) return lo;
    if (x > hi) return hi;
    return x;
}
fn safeDiv(a: f64, b: f64) f64 { return if (@abs(b) < 0.000001) 0 else a / b; }

pub fn sampleInput() HouseholdInput { return .{}; }

pub fn analyze(allocator: std.mem.Allocator, input: HouseholdInput) !Analysis {
    const horizon = if (input.buffer_horizon_months <= 0) 6 else input.buffer_horizon_months;
    const fixed_total = input.fixed_costs + input.debt_payments;
    const displacement = fixed_total + input.variable_spending;
    const reliable_income = input.monthly_income * clamp(input.income_reliability, 0, 1);
    const liquid_support = (input.emergency_fund + input.liquid_assets) / horizon;
    const free_surface_penalty = (input.variable_spending * clamp(input.variable_volatility, 0, 2) * 0.55) + (input.tempting_cash / horizon * 0.65);
    const reserve_buoyancy = input.reserve_borrowing_capacity / horizon;
    const buoyancy = reliable_income + liquid_support + input.flexible_cut_capacity;
    const fixed_ratio = safeDiv(fixed_total, @max(input.monthly_income, 1));
    const debt_pressure = safeDiv(input.debt_payments, @max(input.monthly_income, 1)) + safeDiv(input.debt_balance, @max(input.monthly_income * 12, 1)) * 0.35;
    const volatility_pressure = (1 - clamp(input.income_reliability, 0, 1)) * 0.8 + clamp(input.variable_volatility, 0, 2) * 0.35;
    const center_of_gravity = fixed_ratio * 3.2 + debt_pressure * 1.8 + volatility_pressure + safeDiv(input.liabilities, @max(input.other_assets + input.liquid_assets + input.emergency_fund, 1)) * 0.45;
    const metacenter = safeDiv(buoyancy + reserve_buoyancy - free_surface_penalty, @max(displacement, 1)) * 3.0;
    const gm = metacenter - center_of_gravity;
    const gm_score = gm * 100.0;
    const monthly_surplus = input.monthly_income - displacement;
    const emergency_months = safeDiv(input.emergency_fund + input.liquid_assets, @max(displacement, 1));
    const righting_moment = gm * displacement;
    const load_line_fixed_limit = @max(0, input.monthly_income * 0.55 - input.debt_payments * 0.35 - free_surface_penalty * 0.2);
    const target_gm: f64 = 0.35;
    const ballast_needed = @max(0, (target_gm - gm) * displacement * 0.65);
    const debt_trim = safeDiv(input.debt_payments, @max(fixed_total, 1));
    const income_volatility_trim = 1 - clamp(input.income_reliability, 0, 1);
    const capsize_angle = clamp(45 + gm * 28, 5, 75);
    const net_worth = input.other_assets + input.liquid_assets + input.emergency_fund - input.liabilities;

    var recs = std.ArrayList([]const u8).init(allocator);
    var warns = std.ArrayList([]const u8).init(allocator);
    errdefer recs.deinit();
    errdefer warns.deinit();

    if (gm < 0) try warns.append("Negative GM: the household is capsizing under current load; any shock may force debt or missed bills.");
    if (gm >= 0 and gm < 0.25) try warns.append("Tender vessel: stability is positive but small shocks create a large roll.");
    if (fixed_total > load_line_fixed_limit) try warns.append("Load-line warning: fixed obligations sit above the safe monthly Plimsoll mark.");
    if (debt_trim > 0.28) try warns.append("Debt-heavy trim: debt service is pulling the bow down and raising the financial center of gravity.");
    if (income_volatility_trim > 0.25) try warns.append("Volatile-income trim: unreliable income reduces reserve buoyancy.");
    if (free_surface_penalty > displacement * 0.09) try warns.append("Free-surface penalty: irregular or tempting cash is sloshing enough to reduce real stability.");
    if (monthly_surplus < 0) try warns.append("Overspending: displacement exceeds monthly income before any shock is applied.");

    if (ballast_needed > 1) try recs.append("Add ballast: build or segregate emergency reserves until GM is comfortably positive.");
    if (fixed_total > input.monthly_income * 0.5) try recs.append("Lower G: refinance, cancel, or retire fixed payments that cannot be cut within 30 days.");
    if (input.variable_volatility > 0.25) try recs.append("Compartmentalize free-surface cash with sinking funds for car, medical, gifts, and annual bills.");
    if (input.flexible_cut_capacity < input.monthly_income * 0.08) try recs.append("Increase righting moment by identifying fast cuts or backup income equal to at least 8% of income.");
    if (emergency_months < 3) try recs.append("Raise reserve buoyancy toward three months of displacement before adding distant goals.");
    if (recs.items.len == 0) try recs.append("Maintain course: preserve the ballast reserve and keep fixed costs below the load line.");

    var damage = std.ArrayList(DamageResult).init(allocator);
    errdefer damage.deinit();
    try appendDamage(&damage, "20% income squall", gm, displacement, input.monthly_income * 0.20, @max(monthly_surplus, 1));
    try appendDamage(&damage, "car repair compartment flooded", gm, displacement, 1800, @max(monthly_surplus, 1));
    try appendDamage(&damage, "medical bill compartment flooded", gm, displacement, 3200, @max(monthly_surplus, 1));
    try appendDamage(&damage, "one-month job loss", gm, displacement, input.monthly_income, @max(monthly_surplus + input.flexible_cut_capacity, 1));
    for (input.shocks) |s| {
        const shock_load = input.monthly_income * s.income_loss_percent / 100.0 * @max(s.months, 1) + s.one_time_cost + s.monthly_cost_increase * @max(s.months, 1);
        try appendDamage(&damage, s.name, gm, displacement, shock_load, @max(monthly_surplus + input.flexible_cut_capacity, 1));
    }

    var curve = std.ArrayList(CurvePoint).init(allocator);
    errdefer curve.deinit();
    var p: f64 = 5;
    while (p <= 50.1) : (p += 5) {
        const rm = righting_moment - input.monthly_income * (p / 100.0);
        try curve.append(.{ .shock_percent = p, .righting_moment = rm, .stable = rm >= 0 });
    }

    return .{
        .displacement = displacement,
        .buoyancy = buoyancy,
        .center_of_gravity = center_of_gravity,
        .metacenter = metacenter,
        .gm = gm,
        .gm_score = gm_score,
        .classification = classify(gm),
        .righting_moment = righting_moment,
        .monthly_surplus = monthly_surplus,
        .emergency_months = emergency_months,
        .free_surface_penalty = free_surface_penalty,
        .load_line_fixed_limit = load_line_fixed_limit,
        .ballast_needed = ballast_needed,
        .debt_trim = debt_trim,
        .income_volatility_trim = income_volatility_trim,
        .capsize_angle = capsize_angle,
        .net_worth = net_worth,
        .recommendations = try recs.toOwnedSlice(),
        .warnings = try warns.toOwnedSlice(),
        .damage = try damage.toOwnedSlice(),
        .righting_curve = try curve.toOwnedSlice(),
    };
}

fn appendDamage(list: *std.ArrayList(DamageResult), name: []const u8, gm: f64, displacement: f64, shock_load: f64, recovery_monthly: f64) !void {
    const after = gm - safeDiv(shock_load, @max(displacement, 1));
    const months = if (recovery_monthly <= 0) 999 else shock_load / recovery_monthly;
    try list.append(.{ .name = name, .gm_after = after, .months_to_recover = months, .status = classify(after) });
}

pub fn classify(gm: f64) []const u8 {
    if (gm >= 0.75) return "stiff";
    if (gm >= 0.25) return "stable";
    if (gm >= 0.05) return "tender";
    if (gm >= 0) return "neutral";
    return "capsizing";
}

pub fn deinitAnalysis(allocator: std.mem.Allocator, a: Analysis) void {
    allocator.free(a.recommendations);
    allocator.free(a.warnings);
    allocator.free(a.damage);
    allocator.free(a.righting_curve);
}

pub fn defaultsJson(allocator: std.mem.Allocator) ![]u8 {
    return try std.json.stringifyAlloc(allocator, sampleInput(), .{});
}

pub fn analyzeJson(allocator: std.mem.Allocator, body: []const u8) ![]u8 {
    var parsed = try std.json.parseFromSlice(HouseholdInput, allocator, body, .{ .ignore_unknown_fields = true });
    defer parsed.deinit();
    const result = try analyze(allocator, parsed.value);
    defer deinitAnalysis(allocator, result);
    return try std.json.stringifyAlloc(allocator, result, .{ .whitespace = .indent_2 });
}

test "stable household has positive GM" {
    const a = try analyze(std.testing.allocator, .{ .monthly_income = 8000, .fixed_costs = 2200, .debt_payments = 200, .emergency_fund = 25000, .liquid_assets = 8000, .variable_spending = 1600, .income_reliability = 0.98, .flexible_cut_capacity = 900 });
    defer deinitAnalysis(std.testing.allocator, a);
    try std.testing.expect(a.gm > 0.25);
    try std.testing.expect(!std.mem.eql(u8, a.classification, "capsizing"));
}

test "overloaded household capsizes" {
    const a = try analyze(std.testing.allocator, .{ .monthly_income = 4200, .fixed_costs = 2800, .debt_payments = 900, .debt_balance = 30000, .emergency_fund = 100, .liquid_assets = 200, .variable_spending = 1200, .income_reliability = 0.75, .variable_volatility = 0.7 });
    defer deinitAnalysis(std.testing.allocator, a);
    try std.testing.expect(a.gm < 0);
    try std.testing.expect(std.mem.eql(u8, a.classification, "capsizing"));
}

test "free surface penalty rises with volatility" {
    const calm = try analyze(std.testing.allocator, .{ .variable_volatility = 0.05, .tempting_cash = 100 });
    defer deinitAnalysis(std.testing.allocator, calm);
    const slosh = try analyze(std.testing.allocator, .{ .variable_volatility = 0.9, .tempting_cash = 3000 });
    defer deinitAnalysis(std.testing.allocator, slosh);
    try std.testing.expect(slosh.free_surface_penalty > calm.free_surface_penalty);
    try std.testing.expect(slosh.gm < calm.gm);
}

test "ballast recommendation appears for tender vessel" {
    const a = try analyze(std.testing.allocator, .{ .monthly_income = 5000, .fixed_costs = 2500, .debt_payments = 600, .emergency_fund = 0, .liquid_assets = 300, .variable_spending = 1500, .income_reliability = 0.82 });
    defer deinitAnalysis(std.testing.allocator, a);
    try std.testing.expect(a.ballast_needed > 0);
    try std.testing.expect(a.recommendations.len > 0);
}

test "damage stability includes job loss and worsens GM" {
    const a = try analyze(std.testing.allocator, sampleInput());
    defer deinitAnalysis(std.testing.allocator, a);
    try std.testing.expect(a.damage.len >= 4);
    try std.testing.expect(a.damage[3].gm_after < a.gm);
}

test "righting curve contains ten shock samples" {
    const a = try analyze(std.testing.allocator, sampleInput());
    defer deinitAnalysis(std.testing.allocator, a);
    try std.testing.expectEqual(@as(usize, 10), a.righting_curve.len);
    try std.testing.expectEqual(@as(f64, 5), a.righting_curve[0].shock_percent);
}
