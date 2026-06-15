-- util.lua
-- Shared helpers for challenge issuance and verification.

local hmac   = require "resty.hmac"
local sha256 = require "resty.sha256"
local str    = require "resty.string"

local _M = {}

-- Build a tamper-proof nonce: base64( timestamp . hex(HMAC(secret, timestamp)) )
function _M.make_nonce(secret)
    local ts = tostring(ngx.time())
    local h  = hmac:new(secret, hmac.ALGOS.SHA256)
    if not h then
        return nil, "failed to create HMAC object"
    end
    h:update(ts)
    local sig = str.to_hex(h:final())
    return ngx.encode_base64(ts .. "." .. sig)
end

-- Verify the nonce was issued by us and has not expired.
function _M.verify_nonce(nonce_b64, secret, ttl)
    local decoded = ngx.decode_base64(nonce_b64)
    if not decoded then
        return false, "base64 decode failed"
    end

    local ts, sig = decoded:match("^(%d+)%.([0-9a-f]+)$")
    if not ts or not sig then
        return false, "malformed nonce"
    end

    if ngx.time() - tonumber(ts) > ttl then
        return false, "nonce expired"
    end

    local h = hmac:new(secret, hmac.ALGOS.SHA256)
    if not h then
        return false, "failed to create HMAC object"
    end
    h:update(ts)
    local expected = str.to_hex(h:final())

    if sig ~= expected then
        return false, "invalid nonce signature"
    end

    return true
end

-- Verify SHA256(nonce + solution) has `difficulty` leading zero bits.
function _M.verify_pow(nonce, solution, difficulty)
    local d = sha256:new()
    if not d then
        return false, "failed to create SHA256 object"
    end
    d:update(nonce .. solution)
    local hash = str.to_hex(d:final())

    local required_hex = math.floor(difficulty / 4)
    local remaining    = difficulty % 4

    if hash:sub(1, required_hex) ~= string.rep("0", required_hex) then
        return false, "insufficient leading zeros"
    end

    if remaining > 0 then
        local next_nibble = tonumber(hash:sub(required_hex + 1, required_hex + 1), 16)
        if next_nibble >= math.pow(2, 4 - remaining) then
            return false, "insufficient leading zero bits"
        end
    end

    return true
end

return _M
