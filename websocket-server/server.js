const WebSocket = require('ws');

const wss = new WebSocket.Server({ port: 8080 });

wss.on('connection', function connection(ws) {
  console.log('Client connected');
  
  ws.send('Hello from WebSocket server!');
  
  ws.on('message', function incoming(message) {
    console.log('Received:', message.toString());
    
    const userMessage = message.toString();
    const responses = [
      `Processing: ${userMessage}`,
      `Analyzing: ${userMessage}`,
      `Almost done: ${userMessage}`,
      `Complete: ${userMessage}`
    ];

    responses.forEach((response, index) => {
      setTimeout(() => {
        if (ws.readyState === WebSocket.OPEN) {
          ws.send(response);
        }
      }, (index + 1) * 2000);
    });
  });
  
  ws.on('close', function close() {
    console.log('Client disconnected');
  });
});

console.log('WebSocket server running on port 8080');
