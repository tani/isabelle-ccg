import {createServer} from 'node:http';
import {readFile} from 'node:fs/promises';
import {extname, resolve} from 'node:path';
import {fileURLToPath} from 'node:url';

const root = fileURLToPath(new URL('../build/site/', import.meta.url));
const types = {'.html':'text/html', '.css':'text/css', '.js':'text/javascript',
  '.pdf':'application/pdf', '.svg':'image/svg+xml', '.png':'image/png', '.woff2':'font/woff2'};

export function serve(port = 0) {
  return createServer(async (req, res) => {
    try {
      const path = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
      const file = resolve(root, '.' + path + (path.endsWith('/') ? 'index.html' : ''));
      if (!file.startsWith(root)) return res.writeHead(403).end();
      const data = await readFile(file);
      res.writeHead(200, {'Content-Type': types[extname(file)] || 'application/octet-stream'}).end(data);
    } catch {
      res.writeHead(404).end();
    }
  }).listen(port, '127.0.0.1');
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  serve(8080).on('listening', () => console.log('http://127.0.0.1:8080/'));
}
