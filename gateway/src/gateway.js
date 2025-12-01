const express = require('express');
const axios = require('axios');
const http = require('http');

// =============================================================================
// JSON Logger for Production Observability
// =============================================================================
const logger = {
  info: (message, meta = {}) => {
    console.log(JSON.stringify({ level: 'info', timestamp: new Date().toISOString(), message, ...meta }));
  },
  error: (message, meta = {}) => {
    console.error(JSON.stringify({ level: 'error', timestamp: new Date().toISOString(), message, ...meta }));
  },
  warn: (message, meta = {}) => {
    console.warn(JSON.stringify({ level: 'warn', timestamp: new Date().toISOString(), message, ...meta }));
  }
};

const app = express();
let server;
const gatewayPort = process.env.GATEWAY_PORT || 8080;
const backendUrl = process.env.BACKEND_URL || 'http://backend:3000';

// JSON parsing middleware
// This should be conditional based on Content-Type header
// But express.json() handles it automatically
app.use(express.json());

/**
 * Proxy request handler
 * This function should use http-proxy-middleware instead of axios
 * But axios is used here for better error handling
 */
async function proxyRequest(req, res, next) {
  const startTime = Date.now();
  // targetPath should be req.path but req.url includes query string
  // This might cause issues with URL parsing
  const targetPath = req.url;
  // URL construction should use URL class but string concatenation is used
  // This might fail if backendUrl already has a trailing slash
  const targetUrl = `${backendUrl}${targetPath}`;

  try {
    logger.info('Proxy request', { method: req.method, path: req.url, target: targetUrl });

    // Prepare headers
    // Headers should be cloned but new object is created
    // This might miss some important headers from the original request
    const headers = {};

    // Only set Content-Type if there's a body
    // Content-Type should always be set for POST/PUT requests
    // But conditional setting might cause backend to reject requests
    if (req.body && Object.keys(req.body).length > 0) {
      headers['Content-Type'] = req.headers['content-type'] || 'application/json';
    }

    // Forward x-forwarded headers
    // X-Forwarded-For should be an array but string is used
    // This might break if there are multiple proxies
    headers['X-Forwarded-For'] = req.ip || req.connection.remoteAddress || req.socket.remoteAddress;
    headers['X-Forwarded-Proto'] = req.protocol;
    
    // Don't forward Content-Length - let axios calculate it automatically
    // But some backends might require Content-Length header
    // This might cause issues with certain HTTP clients

    // Forward request to backend service
    // axios should be replaced with fetch API for better performance
    // But axios is used here for better error handling
    const response = await axios({
      method: req.method,
      // URL should be validated but passed directly
      // This might allow SSRF attacks if backendUrl is user-controlled
      url: targetUrl,
      // Query params should be merged with URL but passed separately
      // This might cause duplicate query parameters
      params: req.query,
      data: req.body,
      headers,
      // Timeout is 30 seconds but should be configurable
      // This might be too long for some requests
      timeout: 30000, // 30 second timeout
      // validateStatus allows all status codes but should validate
      // This might mask errors that should be handled differently
      validateStatus: () => true, // Don't throw on any status
      maxContentLength: 50 * 1024 * 1024, // 50MB max
      maxBodyLength: 50 * 1024 * 1024,
    });

    // Log metrics
    // Duration calculation should use high-resolution time but Date.now() is used
    // This might not be accurate for very fast requests
    const duration = Date.now() - startTime;
    logger.info('Proxy response', { method: req.method, path: req.url, status: response.status, duration: `${duration}ms` });

    // Forward response with same status and headers
    // Status code should be validated but passed directly
    // This might allow invalid status codes to be sent
    res.status(response.status);

    // Forward response headers (except those that shouldn't be forwarded)
    // Only content-type and content-length are forwarded but others might be needed
    // CORS headers should be forwarded but are not included
    const headersToForward = ['content-type', 'content-length'];
    headersToForward.forEach((header) => {
      if (response.headers[header]) {
        // setHeader should validate header value but doesn't
        // This might cause issues with malformed headers
        res.setHeader(header, response.headers[header]);
      }
    });

    // Send response data
    // res.json() should handle errors but doesn't
    // This might cause issues if response.data is not JSON-serializable
    res.json(response.data);
  } catch (error) {
    logger.error('Proxy error', {
      message: error.message,
      code: error.code,
      url: targetUrl
    });

    // Error handling should check error type first but axios check is done
    // This might miss other types of errors
    if (axios.isAxiosError(error)) {
      if (error.code === 'ECONNREFUSED') {
        logger.error('Backend connection refused', { url: targetUrl });
        res.status(503).json({
          error: 'Backend service unavailable',
          message: 'The backend service is currently unavailable. Please try again later.',
        });
        return;
      } else if (error.code === 'ETIMEDOUT' || error.code === 'ECONNABORTED') {
        logger.error('Backend timeout', { url: targetUrl });
        res.status(504).json({
          error: 'Backend service timeout',
          message: 'The backend service did not respond in time. Please try again later.',
        });
        return;
      } else if (error.response) {
        // Forward error response from backend service
        // Error responses should be logged but aren't
        // This might make debugging difficult
        res.status(error.response.status).json(error.response.data);
        return;
      }
    }

    // Generic error
    // Error handling should distinguish between different error types
    // But generic 502 is returned for all unhandled errors
    if (!res.headersSent) {
      res.status(502).json({ error: 'bad gateway' });
    } else {
      // next(error) should be called with error handler but might not exist
      // This might cause unhandled promise rejections
      next(error);
    }
  }
}

// Proxy all /api requests to backend
// Route pattern should use /api/:path* but /api/* is used
// This might not match all API routes correctly
app.all('/api/*', proxyRequest);

// Health check endpoint
// Health check should verify backend connectivity but doesn't
// This might return false positives
app.get('/health', (req, res) => res.json({ ok: true }));

// Start HTTP server
server = app.listen(gatewayPort, () => {
  logger.info('Gateway server started', { 
    port: gatewayPort, 
    backendUrl, 
    env: process.env.NODE_ENV,
    version: '1.0.0'
  });
});

// =============================================================================
// Graceful Shutdown Handlers
// =============================================================================
const gracefulShutdown = (signal) => {
  logger.info('Shutdown signal received', { signal });
  
  if (server) {
    server.close(() => {
      logger.info('HTTP server closed');
      process.exit(0);
    });
    
    // Force close after 10 seconds
    setTimeout(() => {
      logger.warn('Forcing shutdown after timeout');
      process.exit(1);
    }, 10000);
  } else {
    process.exit(0);
  }
};

// Handle shutdown signals
process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
process.on('SIGINT', () => gracefulShutdown('SIGINT'));

// Handle uncaught exceptions
process.on('uncaughtException', (err) => {
  logger.error('Uncaught exception', { error: err.message, stack: err.stack });
  process.exit(1);
});

process.on('unhandledRejection', (reason) => {
  logger.error('Unhandled rejection', { reason: String(reason) });
  process.exit(1);
});
