const test = require("node:test");
const assert = require("node:assert/strict");

test("ResolveHub starter package metadata is valid", () => {
  const pkg = require("../package.json");
  assert.equal(pkg.name, "resolvehub-backend");
  assert.ok(pkg.dependencies.express);
  assert.ok(pkg.dependencies.mysql2);
});
