import { useState, useEffect } from 'react';

export default function Home() {
  const [socket, setSocket] = useState(null);
  const [message, setMessage] = useState('');
  const [messages, setMessages] = useState([]);
  const [isLoading, setIsLoading] = useState(false);
  const [currentRequestId, setCurrentRequestId] = useState(null);

  useEffect(() => {
    const ws = new WebSocket('ws://localhost:30001');
    
    ws.onopen = () => {
      console.log('Connected to WebSocket');
      setSocket(ws);
    };
    
    ws.onmessage = (event) => {
      const messageData = event.data;
      setMessages(prev => [...prev, { text: messageData, timestamp: Date.now() }]);

      if (messageData.startsWith('Complete:')) {
        setIsLoading(false);
        setCurrentRequestId(null);
      }
    };
    
    ws.onclose = () => {
      console.log('Disconnected from WebSocket');
      setSocket(null);
    };
    
    return () => {
      ws.close();
    };
  }, []);

  const sendMessage = () => {
    if (socket && message && !isLoading) {
      setIsLoading(true);
      setCurrentRequestId(Date.now());
      socket.send(message);
      setMessage('');
    }
  };

  const getMessageIcon = (messageText) => {
    if (messageText.startsWith('Complete:')) return '✅';
    if (messageText.startsWith('Processing:') || messageText.startsWith('Analyzing:') || messageText.startsWith('Almost done:')) return '⏳';
    return '';
  };

  return (
    <div style={{ padding: '20px' }}>
      <h1>WebSocket Client</h1>
      <div style={{ marginBottom: '20px' }}>
        <input
          type="text"
          value={message}
          onChange={(e) => setMessage(e.target.value)}
          placeholder="Enter message"
          style={{ marginRight: '10px', padding: '5px' }}
          disabled={isLoading}
        />
        <button onClick={sendMessage} disabled={!socket || isLoading}>
          {isLoading ? '⏳ Processing...' : 'Send'}
        </button>
      </div>
      <div>
        <h3>Messages:</h3>
        <ul style={{ listStyle: 'none', padding: 0 }}>
          {messages.map((msg, index) => (
            <li key={index} style={{ margin: '10px 0', padding: '10px', backgroundColor: '#f5f5f5', borderRadius: '5px' }}>
              <span style={{ marginRight: '10px' }}>{getMessageIcon(msg.text)}</span>
              {msg.text}
            </li>
          ))}
        </ul>
        {isLoading && (
          <div style={{ padding: '10px', fontStyle: 'italic', color: '#666' }}>
            ⏳ Waiting for responses...
          </div>
        )}
      </div>
    </div>
  );
}
