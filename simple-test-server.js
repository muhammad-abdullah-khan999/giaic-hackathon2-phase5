// Simple test server to verify if the environment works
const http = require('http');
const port = process.env.MCP_SERVER_PORT || 7860;

console.log(`Starting simple test server on port ${port}...`);

const server = http.createServer((req, res) => {
  console.log(`Received request to ${req.url}`);

  if (req.url === '/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({
      status: 'ok',
      message: 'Simple test server is running',
      timestamp: new Date().toISOString()
    }));
  } else {
    res.writeHead(200, { 'Content-Type': 'text/plain' });
    res.end('Simple test server is working!\n');
  }
});

server.listen(port, '0.0.0.0', () => {
  console.log(`Simple test server listening on port ${port}`);
});

// Keep the process alive
setInterval(() => {
  console.log('Server heartbeat');
}, 30000);

process.on('SIGTERM', () => {
  console.log('Received SIGTERM, shutting down gracefully...');
  server.close(() => {
    console.log('Server closed');
    process.exit(0);
  });
});

process.on('SIGINT', () => {
  console.log('Received SIGINT, shutting down gracefully...');
  server.close(() => {
    console.log('Server closed');
    process.exit(0);
  });
});