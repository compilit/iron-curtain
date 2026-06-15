local util       = require "util"
local secret     = ngx.var.challenge_secret
local difficulty = tonumber(ngx.var.challenge_difficulty)
local ttl        = tonumber(ngx.var.challenge_ttl)
local nonces     = ngx.shared.used_nonces

local function reject(status, message)
    ngx.header["Content-Type"] = "application/json"
    ngx.status = status
    ngx.say('{"error":"' .. message .. '"}')
    ngx.exit(status)
end

-- Browser CORS preflight: let it through, do NOT consume the nonce.
if ngx.req.get_method() == "OPTIONS" then
    ngx.status = 204
    ngx.exit(204)
end

local headers  = ngx.req.get_headers()
local nonce    = headers["x-challenge-nonce"]
local solution = headers["x-challenge-solution"]

if not nonce or not solution then
    reject(428, "challenge required: include X-Challenge-Nonce and X-Challenge-Solution headers")
end

local seen = nonces:get(nonce)
if seen then
    reject(403, "nonce already used")
end

local ok, err = util.verify_nonce(nonce, secret, ttl)
if not ok then
    reject(403, "invalid nonce: " .. (err or "unknown"))
end

ok, err = util.verify_pow(nonce, solution, difficulty)
if not ok then
    reject(403, "invalid proof of work: " .. (err or "unknown"))
end

nonces:set(nonce, 1, ttl)
-- falls through to proxy_pass
