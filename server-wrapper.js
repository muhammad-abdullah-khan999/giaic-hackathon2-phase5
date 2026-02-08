// server-wrapper.js - Wrapper script for better error handling
const { spawn } = require('child_process');

console.log('Starting server wrapper...');

// Spawn the tsx process to run the server
const serverProcess = spawn('npx', ['tsx', 'server.ts'], {
  stdio: 'inherit',
  env: { ...process.env }
});

serverProcess.on('error', (err) => {
  console.error('Failed to start server:', err);
});

serverProcess.on('close', (code) => {
  console.log(`Server process exited with code ${code}`);
});

serverProcess.on('disconnect', () => {
  console.log('Server process disconnected');
});

process.on('SIGTERM', () => {
  console.log('Received SIGTERM, shutting down gracefully...');
  serverProcess.kill('SIGTERM');
});

process.on('SIGINT', () => {
  console.log('Received SIGINT, shutting down gracefully...');
  serverProcess.kill('SIGINT');
});