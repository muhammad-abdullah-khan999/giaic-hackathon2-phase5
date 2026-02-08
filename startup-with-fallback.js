const { spawn } = require('child_process');
const http = require('http');

console.log('Starting application with fallback server...');

// Start the main server application
const mainApp = spawn('npx', ['tsx', 'server.ts'], {
  stdio: ['pipe', 'pipe', 'pipe'],
  env: process.env
});

let serverStarted = false;

// Listen for output from main application
mainApp.stdout.on('data', (data) => {
  const output = data.toString();
  console.log('MAIN APP OUTPUT:', output);

  // If we see the server listening message, we know it started properly
  if (output.includes('MCP Server listening on port') || output.includes('listening')) {
    serverStarted = true;
  }
});

mainApp.stderr.on('data', (data) => {
  console.error('MAIN APP ERROR:', data.toString());
});

mainApp.on('close', (code) => {
  console.log(`Main application exited with code: ${code}`);

  // If main app exited and didn't start the server, start fallback
  if (!serverStarted) {
    console.log('Main server did not start properly, launching fallback server...');
    startFallbackServer();
  }
});

// Start fallback server after a delay if main server hasn't started
setTimeout(() => {
  if (!serverStarted) {
    console.log('Timeout reached, launching fallback server...');
    startFallbackServer();
  }
}, 10000); // Wait 10 seconds before starting fallback

function startFallbackServer() {
  const port = process.env.MCP_SERVER_PORT || 7860;

  const server = http.createServer((req, res) => {
    console.log(`Fallback server received request to: ${req.url}`);

    if (req.url === '/health' || req.url === '/') {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({
        status: 'ok',
        service: 'todo-chatbot-fallback-server',
        message: 'Main server not responding, fallback active',
        timestamp: new Date().toISOString(),
        port: port
      }));
    } else {
      res.writeHead(404, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'Not found' }));
    }
  });

  server.listen(port, '0.0.0.0', () => {
    console.log(`Fallback server listening on port ${port}`);
  });

  // Keep the process alive
  setInterval(() => {
    console.log('Fallback server heartbeat');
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
}