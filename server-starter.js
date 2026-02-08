#!/usr/bin/env node

// server-starter.js - A robust wrapper for the server.ts file

console.log('Starting server-starter.js...');

async function startServer() {
  try {
    console.log('Attempting to import server...');

    // Dynamically import the server module
    const { MCPServer } = await import('./server.ts');

    console.log('Server module imported successfully');

    // Use port from environment variable or default to 7860
    const port = parseInt(process.env.PORT || process.env.MCP_SERVER_PORT || '7860');
    console.log(`Attempting to start server on port ${port}...`);

    // Create and start the server
    const server = new MCPServer(port);

    console.log(`MCP Server started successfully on port ${port}`);

    // Keep the process alive with a heartbeat
    setInterval(() => {
      console.log('Server heartbeat - still running');
    }, 30000);

    // Handle process termination gracefully
    process.on('SIGTERM', () => {
      console.log('Received SIGTERM, shutting down gracefully...');
      server.close();
      process.exit(0);
    });

    process.on('SIGINT', () => {
      console.log('Received SIGINT, shutting down gracefully...');
      server.close();
      process.exit(0);
    });

  } catch (error) {
    console.error('Error starting server:', error);
    console.error('Error stack:', error.stack);

    // Start a basic HTTP server as fallback
    console.log('Starting fallback server...');
    const http = require('http');
    const server = http.createServer((req, res) => {
      res.writeHead(200, {'Content-Type': 'application/json'});
      res.end(JSON.stringify({
        status: 'fallback-server-running',
        error: error.message,
        timestamp: new Date().toISOString()
      }));
    });

    const port = parseInt(process.env.PORT || process.env.MCP_SERVER_PORT || '7860');
    server.listen(port, '0.0.0.0', () => {
      console.log(`Fallback server listening on port ${port}`);
    });

    // Keep the process alive
    setInterval(() => {
      console.log('Fallback server heartbeat');
    }, 30000);
  }
}

// Start the server
startServer();

// Keep the main process alive
setInterval(() => {
  // This ensures the process doesn't exit
}, 60000);