const WebSocket = require('ws');

const wss = new WebSocket.Server({ port: 8080 });

wss.on('connection', function connection(ws) {
  console.log('Client connected');
  
  ws.send('Hello from WebSocket server!');
  
  ws.on('message', function incoming(message) {
    console.log('Received:', message.toString());
    ws.send(`Echo: ${message}`);
  });
  
  ws.on('close', function close() {
    console.log('Client disconnected');
  });
});

console.log('WebSocket server running on port 8080');