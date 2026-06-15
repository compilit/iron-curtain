FROM openresty/openresty:alpine

# Vendor lua-resty-hmac directly — no opm, no curl, no network at build time.
COPY hmac.lua /usr/local/openresty/lualib/resty/hmac.lua
