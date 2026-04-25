const std = @import("std");
const keel = @import("keel");

test "sample JSON can be analyzed and returns naval metrics" {
    const allocator = std.testing.allocator;
    const sample = try keel.defaultsJson(allocator);
    defer allocator.free(sample);
    const response = try keel.analyzeJson(allocator, sample);
    defer allocator.free(response);
    try std.testing.expect(std.mem.indexOf(u8, response, "\"classification\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, response, "\"righting_curve\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, response, "\"damage\"") != null);
}

test "custom shock is included in damage stability output" {
    const allocator = std.testing.allocator;
    const body =
        \\{
        \\  "monthly_income": 6000,
        \\  "fixed_costs": 2400,
        \\  "debt_payments": 350,
        \\  "emergency_fund": 9000,
        \\  "variable_spending": 1400,
        \\  "shocks": [{"name":"rent hike", "monthly_cost_increase":450, "months":3}]
        \\}
    ;
    const response = try keel.analyzeJson(allocator, body);
    defer allocator.free(response);
    try std.testing.expect(std.mem.indexOf(u8, response, "rent hike") != null);
}
