const std = @import("std");
const keel = @import("lib.zig");

const INDEX_HTML =
\\<!doctype html>
\\<html lang="en">
\\<head>
\\<meta charset="utf-8" />
\\<meta name="viewport" content="width=device-width, initial-scale=1" />
\\<title>Keel — Household Financial Stability</title>
\\<style>
\\:root{--bg:#07131f;--panel:#0f2030;--ink:#eef7ff;--muted:#9fb4c7;--a:#62d2ff;--ok:#65e6a0;--warn:#ffd166;--bad:#ff6b6b}*{box-sizing:border-box}body{margin:0;font-family:Inter,system-ui,Segoe UI,sans-serif;background:radial-gradient(circle at 20% 0,#123b56,#07131f 48%);color:var(--ink)}header{padding:28px 18px;text-align:center}h1{margin:.1rem;font-size:clamp(2rem,5vw,4rem)}main{max-width:1180px;margin:auto;padding:0 14px 32px;display:grid;grid-template-columns:380px 1fr;gap:18px}.card{background:rgba(15,32,48,.88);border:1px solid #24445e;border-radius:18px;padding:16px;box-shadow:0 16px 50px #0007}label{display:grid;gap:4px;font-size:.9rem;color:var(--muted);margin:9px 0}input{width:100%;padding:10px;border-radius:10px;border:1px solid #31516a;background:#07131f;color:var(--ink)}button{border:0;border-radius:999px;padding:11px 16px;margin:6px 6px 6px 0;background:var(--a);color:#042033;font-weight:800;cursor:pointer}.secondary{background:#20384c;color:var(--ink)}.grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:8px}.metrics{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:10px}.metric{background:#07131f;border:1px solid #263f55;border-radius:14px;padding:10px}.metric b{display:block;font-size:1.35rem}.muted{color:var(--muted)}.status{font-size:1.4rem;font-weight:900}.stiff,.stable{color:var(--ok)}.tender,.neutral{color:var(--warn)}.capsizing{color:var(--bad)}svg{width:100%;min-height:310px;background:linear-gradient(#0a2035 0 58%,#0b4f73 58%);border-radius:16px;border:1px solid #24445e}ul{padding-left:1.2rem}.cols{display:grid;grid-template-columns:1fr 1fr;gap:12px}.pill{display:inline-block;padding:4px 8px;border-radius:999px;background:#17344a;margin:3px}.demoBanner{display:none;background:#2a1f0b;border:1px solid #7b5b16;padding:10px;border-radius:12px;margin:8px 0}@media(max-width:900px){main{grid-template-columns:1fr}.metrics{grid-template-columns:repeat(2,1fr)}.cols{grid-template-columns:1fr}}
\\</style>
\\</head><body>
\\<header><h1>⚓ Keel</h1><p class="muted">Naval architecture for household financial stability. Educational model; not legal, tax, or investment advice.</p></header>
\\<main><section class="card"><h2>Household vessel</h2><div class="grid" id="form"></div><button id="analyze">Analyze stability</button><button class="secondary" id="sample">Load sample</button><button class="secondary" id="demo">30-second capsize → recovery demo</button><div id="demoBanner" class="demoBanner"></div></section>
\\<section class="card"><h2>Hull view</h2><div id="summary"></div><svg id="hull" viewBox="0 0 720 330" role="img"></svg><div class="metrics" id="metrics"></div><div class="cols"><div><h3>Warnings</h3><ul id="warnings"></ul></div><div><h3>Ballast recommendations</h3><ul id="recs"></ul></div></div><h3>Damage stability</h3><div id="damage"></div><h3>Righting curve</h3><div id="curve"></div></section></main>
\\<script>
\\const fields=[['monthly_income','Monthly income'],['income_reliability','Income reliability 0-1'],['fixed_costs','Fixed costs'],['debt_payments','Debt payments'],['debt_balance','Debt balance'],['emergency_fund','Emergency fund ballast'],['variable_spending','Variable spending'],['variable_volatility','Variable volatility 0-1'],['flexible_cut_capacity','Fast monthly cuts'],['liquid_assets','Liquid assets'],['other_assets','Other assets'],['liabilities','Liabilities'],['reserve_borrowing_capacity','Reserve buoyancy'],['tempting_cash','Tempting/slosh cash']];
\\const form=document.getElementById('form');let data={};fields.forEach(([k,l])=>{const lab=document.createElement('label');lab.textContent=l;const i=document.createElement('input');i.type='number';i.step='0.01';i.id=k;i.oninput=()=>data[k]=Number(i.value);lab.appendChild(i);form.appendChild(lab)});
\\async function loadSample(){data=await (await fetch('/api/sample')).json();fields.forEach(([k])=>document.getElementById(k).value=data[k]??0);await analyze()} async function analyze(){fields.forEach(([k])=>data[k]=Number(document.getElementById(k).value||0));const r=await (await fetch('/api/analyze',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)})).json();render(r)}
\\function money(x){return '$'+Math.round(x).toLocaleString()} function li(arr,id){document.getElementById(id).innerHTML=(arr.length?arr:['Clear water: no major items.']).map(x=>'<li>'+x+'</li>').join('')}
\\function render(r){document.getElementById('summary').innerHTML=`<p class="status ${r.classification}">GM ${r.gm_score.toFixed(0)} — ${r.classification.toUpperCase()}</p>`;const heel=Math.max(-28,Math.min(28,-r.gm*18));const gy=150+Math.max(-40,Math.min(70,r.center_of_gravity*22));const by=205-Math.max(-20,Math.min(70,r.buoyancy/(r.displacement||1)*35));const my=by-r.gm*55;document.getElementById('hull').innerHTML=`<line x1="0" y1="192" x2="720" y2="192" stroke="#62d2ff" stroke-width="3" stroke-dasharray="10 8"/><text x="20" y="184" fill="#9fd">load line</text><g transform="translate(360 190) rotate(${heel})"><path d="M-230,-45 C-155,75 155,75 230,-45 C110,15 -110,15 -230,-45Z" fill="#d7ecff" stroke="#07131f" stroke-width="4"/><rect x="-95" y="25" width="190" height="24" rx="8" fill="#30465b"/><text x="0" y="43" text-anchor="middle" fill="#fff">ballast ${money(r.ballast_needed)} needed</text></g><circle cx="300" cy="${gy}" r="13" fill="#ff6b6b"/><text x="318" y="${gy+5}" fill="#fff">G obligations</text><circle cx="410" cy="${by}" r="13" fill="#65e6a0"/><text x="428" y="${by+5}" fill="#fff">B buoyancy</text><circle cx="360" cy="${my}" r="12" fill="#ffd166"/><text x="378" y="${my+5}" fill="#fff">M recovery</text><text x="360" y="310" text-anchor="middle" fill="#eef">capsize angle ${r.capsize_angle.toFixed(0)}° • free-surface penalty ${money(r.free_surface_penalty)}</text>`;document.getElementById('metrics').innerHTML=[['Displacement',money(r.displacement)],['Buoyancy',money(r.buoyancy)],['Monthly surplus',money(r.monthly_surplus)],['Reserve months',r.emergency_months.toFixed(1)],['Load-line fixed max',money(r.load_line_fixed_limit)],['Righting moment',money(r.righting_moment)],['Net worth',money(r.net_worth)],['Debt trim',(r.debt_trim*100).toFixed(0)+'%']].map(m=>`<div class="metric"><span class="muted">${m[0]}</span><b>${m[1]}</b></div>`).join('');li(r.warnings,'warnings');li(r.recommendations,'recs');document.getElementById('damage').innerHTML=r.damage.map(d=>`<span class="pill ${d.status}">${d.name}: ${d.status}, recover ${d.months_to_recover.toFixed(1)} mo</span>`).join('');document.getElementById('curve').innerHTML=r.righting_curve.map(p=>`<span class="pill ${p.stable?'stable':'capsizing'}">${p.shock_percent.toFixed(0)}%: ${money(p.righting_moment)}</span>`).join('')}
\\async function demo(){const b=document.getElementById('demoBanner');b.style.display='block';b.textContent='Step 1: overloaded, top-heavy budget capsizes.';Object.assign(data,{monthly_income:4800,income_reliability:.72,fixed_costs:2900,debt_payments:850,debt_balance:26000,emergency_fund:200,liquid_assets:350,variable_spending:1450,variable_volatility:.75,flexible_cut_capacity:150,liabilities:31000,tempting_cash:1600});fields.forEach(([k])=>document.getElementById(k).value=data[k]??0);await analyze();setTimeout(async()=>{b.textContent='Step 2: add ballast, lower G, compartmentalize slosh cash — the vessel rights itself.';Object.assign(data,{fixed_costs:2250,debt_payments:500,emergency_fund:7000,liquid_assets:1800,variable_spending:1150,variable_volatility:.18,flexible_cut_capacity:650,tempting_cash:150,income_reliability:.9});fields.forEach(([k])=>document.getElementById(k).value=data[k]??0);await analyze()},15000)}
\\document.getElementById('analyze').onclick=analyze;document.getElementById('sample').onclick=loadSample;document.getElementById('demo').onclick=demo;loadSample();
\\</script></body></html>
;

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);
    var port: u16 = 8080;
    if (args.len > 1 and std.mem.eql(u8, args[1], "--help")) {
        try std.io.getStdErr().writer().print("Usage: {s} [port]\nRuns Keel web app at http://127.0.0.1:8080\n", .{args[0]});
        return;
    }
    if (args.len > 1) port = try std.fmt.parseInt(u16, args[1], 10);

    const address = try std.net.Address.parseIp("127.0.0.1", port);
    var server = try address.listen(.{ .reuse_address = true });
    defer server.deinit();
    try std.io.getStdOut().writer().print("Keel listening on http://127.0.0.1:{d}\n", .{port});
    while (true) {
        var conn = try server.accept();
        defer conn.stream.close();
        handleConnection(allocator, conn.stream) catch |err| {
            std.debug.print("request error: {s}\n", .{@errorName(err)});
        };
    }
}

fn handleConnection(allocator: std.mem.Allocator, stream: std.net.Stream) !void {
    var buffer: [65536]u8 = undefined;
    var total: usize = 0;
    while (total < buffer.len) {
        const n = try stream.read(buffer[total..]);
        if (n == 0) break;
        total += n;
        if (std.mem.indexOf(u8, buffer[0..total], "\r\n\r\n")) |header_end| {
            const headers = buffer[0..header_end];
            const len = contentLength(headers);
            if (total >= header_end + 4 + len) break;
        }
    }
    const req = buffer[0..total];
    const header_end = std.mem.indexOf(u8, req, "\r\n\r\n") orelse return send(stream, 400, "text/plain", "bad request");
    const request_line_end = std.mem.indexOf(u8, req[0..header_end], "\r\n") orelse header_end;
    const line = req[0..request_line_end];
    var parts = std.mem.splitScalar(u8, line, ' ');
    const method = parts.next() orelse "";
    const path = parts.next() orelse "/";
    const body = req[header_end + 4 ..];

    if (std.mem.eql(u8, method, "GET") and std.mem.eql(u8, path, "/")) return send(stream, 200, "text/html; charset=utf-8", INDEX_HTML);
    if (std.mem.eql(u8, method, "GET") and (std.mem.eql(u8, path, "/api/sample") or std.mem.eql(u8, path, "/api/defaults"))) {
        const json = try keel.defaultsJson(allocator);
        defer allocator.free(json);
        return send(stream, 200, "application/json", json);
    }
    if (std.mem.eql(u8, method, "POST") and std.mem.eql(u8, path, "/api/analyze")) {
        const json = keel.analyzeJson(allocator, body) catch |err| {
            var msg_buf: [256]u8 = undefined;
            const msg = try std.fmt.bufPrint(&msg_buf, "{{\"error\":\"invalid analysis input: {s}\"}}", .{@errorName(err)});
            return send(stream, 400, "application/json", msg);
        };
        defer allocator.free(json);
        return send(stream, 200, "application/json", json);
    }
    return send(stream, 404, "text/plain", "not found");
}

fn contentLength(headers: []const u8) usize {
    var lines = std.mem.splitSequence(u8, headers, "\r\n");
    while (lines.next()) |line| {
        if (std.ascii.startsWithIgnoreCase(line, "content-length:")) {
            const v = std.mem.trim(u8, line[15..], " \t");
            return std.fmt.parseInt(usize, v, 10) catch 0;
        }
    }
    return 0;
}

fn send(stream: std.net.Stream, status: u16, ctype: []const u8, body: []const u8) !void {
    const reason = switch (status) { 200 => "OK", 400 => "Bad Request", 404 => "Not Found", else => "OK" };
    try stream.writer().print("HTTP/1.1 {d} {s}\r\nContent-Type: {s}\r\nContent-Length: {d}\r\nConnection: close\r\nAccess-Control-Allow-Origin: *\r\n\r\n", .{ status, reason, ctype, body.len });
    try stream.writeAll(body);
}

test "content length parser" {
    try std.testing.expectEqual(@as(usize, 12), contentLength("POST / HTTP/1.1\r\nContent-Length: 12"));
}

test "index page mentions Keel" {
    try std.testing.expect(std.mem.indexOf(u8, INDEX_HTML, "Keel") != null);
}

test {
    _ = keel;
}
