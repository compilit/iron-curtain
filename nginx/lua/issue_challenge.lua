-- issue_challenge.lua
-- Responds to GET /challenge with a fresh nonce and difficulty level.

local util = require "util"
local cjson = require "cjson"

local secret     = ngx.var.challenge_secret
local difficulty = tonumber(ngx.var.challenge_difficulty)

ngx.header["Access-Control-Allow-Origin"]  = "*"
ngx.header["Access-Control-Allow-Methods"] = "GET, OPTIONS"
ngx.header["Access-Control-Allow-Headers"] = "Content-Type"
ngx.header["Content-Type"]                 = "application/json"

-- Handle preflight
if ngx.req.get_method() == "OPTIONS" then
    ngx.status = 204
    ngx.exit(204)
end

local nonce, err = util.make_nonce(secret)
if not nonce then
    ngx.status = 500
    ngx.say(cjson.encode({ error = "failed to generate nonce: " .. (err or "unknown") }))
    ngx.exit(500)
end

ngx.status = 200
ngx.say(cjson.encode({
    nonce      = nonce,
    difficulty = difficulty,
    ttl        = tonumber(ngx.var.challenge_ttl),
}))
