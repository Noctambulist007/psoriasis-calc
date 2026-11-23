const next = require('next');
const http = require('http');

const dev = false;
const app = next({ dev });
const handle = app.getRequestHandler();

app.prepare().then(() => {
  const port = process.env.PORT || 3000;
  http.createServer(handle).listen(port);
});