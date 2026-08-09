const http = require('http');
const https = require('https');
const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..', 'build', 'web');
const port = Number(process.env.PORT || 8080);
const host = '127.0.0.1';
const types = {
  '.html': 'text/html',
  '.js': 'application/javascript',
  '.css': 'text/css',
  '.json': 'application/json',
  '.png': 'image/png',
  '.wasm': 'application/wasm',
  '.svg': 'image/svg+xml',
};

http
  .createServer((request, response) => {
    const cleanUrl = decodeURIComponent(request.url.split('?')[0]);
    if (cleanUrl === '/api/mymemory') {
      const target = new URL(request.url, 'http://127.0.0.1');
      const remote = new URL('https://api.mymemory.translated.net/get');
      remote.search = target.search;

      https
        .get(remote, {rejectUnauthorized: false}, (remoteResponse) => {
          let data = '';
          remoteResponse.setEncoding('utf8');
          remoteResponse.on('data', (chunk) => {
            data += chunk;
          });
          remoteResponse.on('end', () => {
            response.writeHead(remoteResponse.statusCode || 502, {
              'Content-Type':
                remoteResponse.headers['content-type'] || 'application/json',
              'Cache-Control': 'no-store',
              'Access-Control-Allow-Origin': '*',
            });
            response.end(data);
          });
        })
        .on('error', (error) => {
          response.writeHead(502, {'Content-Type': 'application/json'});
          response.end(JSON.stringify({error: error.message}));
        });
      return;
    }

    if (cleanUrl.startsWith('/api/libre')) {
      let body = '';
      request.on('data', (chunk) => {
        body += chunk;
      });
      request.on('end', () => {
        const targetBase =
          process.env.LIBRE_PROXY_TARGET || 'https://libretranslate.com';
        const suffix = cleanUrl.substring('/api/libre'.length) || '/';
        const query = request.url.includes('?')
          ? `?${request.url.split('?')[1]}`
          : '';
        const remote = new URL(`${suffix}${query}`, targetBase);
        const options = {
          method: request.method,
          rejectUnauthorized: false,
          headers: {
            'Accept': 'application/json',
            'Content-Type': request.headers['content-type'] || 'application/json',
          },
        };

        const proxyRequest = https.request(remote, options, (remoteResponse) => {
          let data = '';
          remoteResponse.setEncoding('utf8');
          remoteResponse.on('data', (chunk) => {
            data += chunk;
          });
          remoteResponse.on('end', () => {
            response.writeHead(remoteResponse.statusCode || 502, {
              'Content-Type':
                remoteResponse.headers['content-type'] || 'application/json',
              'Cache-Control': 'no-store',
              'Access-Control-Allow-Origin': '*',
            });
            response.end(data);
          });
        });

        proxyRequest.on('error', (error) => {
          response.writeHead(502, {'Content-Type': 'application/json'});
          response.end(JSON.stringify({error: error.message}));
        });
        if (body) {
          proxyRequest.write(body);
        }
        proxyRequest.end();
      });
      return;
    }

    let filePath = path.join(root, cleanUrl === '/' ? 'index.html' : cleanUrl);

    if (!filePath.startsWith(root)) {
      response.writeHead(403);
      response.end('Forbidden');
      return;
    }

    if (!fs.existsSync(filePath) || !fs.statSync(filePath).isFile()) {
      filePath = path.join(root, 'index.html');
    }

    fs.readFile(filePath, (error, data) => {
      if (error) {
        response.writeHead(404);
        response.end('Not found');
        return;
      }

      response.writeHead(200, {
        'Content-Type': types[path.extname(filePath)] || 'application/octet-stream',
        'Cache-Control': 'no-store',
      });
      response.end(data);
    });
  })
  .listen(port, host, () => {
    console.log(`Serving ${root} at http://${host}:${port}/`);
  });
