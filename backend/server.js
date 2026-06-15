const http = require('http');

const server = http.createServer((req, res) => {
    const body = {
        ok:      true,
        method:  req.method,
        path:    req.url,
        message: "Challenge passed — you reached the backend.",
        time:    new Date().toISOString(),
    };

    res.writeHead(200, {
        'Content-Type':                'application/json',
        'Access-Control-Allow-Origin': '*',
    });
    res.end(JSON.stringify(body, null, 2));
});

server.listen(3000, () => {
    console.log('Backend listening on :3000');
});
