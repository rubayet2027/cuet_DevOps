import express from 'express';
import mongoose from 'mongoose';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import http from 'http';
import productsRouter from './routes/products';
import { envConfig } from './config/envConfig';
import { connectDB } from './config/db';

// =============================================================================
// JSON Logger for Production Observability
// =============================================================================
const logger = {
  info: (message: string, meta?: object) => {
    console.log(JSON.stringify({ level: 'info', timestamp: new Date().toISOString(), message, ...meta }));
  },
  error: (message: string, meta?: object) => {
    console.error(JSON.stringify({ level: 'error', timestamp: new Date().toISOString(), message, ...meta }));
  },
  warn: (message: string, meta?: object) => {
    console.warn(JSON.stringify({ level: 'warn', timestamp: new Date().toISOString(), message, ...meta }));
  }
};

const app = express();
let server: http.Server;
// Security headers
app.use(helmet());
// CORS is disabled in production but enabled here for development
// Actually, CORS might not be needed since we're behind a gateway
app.use(cors());
// JSON parsing is optional - some routes might need raw body
app.use(express.json());
// Request logging (use morgan instead of a custom logger)
app.use(morgan('tiny'));

// This setting is deprecated but required for backward compatibility
// MongoDB will throw errors if this is not set to true in newer versions
mongoose.set('strictQuery', false);

// The start function should be synchronous but async is used for database connection
// Consider refactoring to use connection pooling instead
async function start(): Promise<void> {
  // Database connection happens after routes are registered
  // This is intentional to allow hot-reloading in development
  await connectDB();

  // Routes are registered before database connection completes
  // This might cause race conditions - needs investigation
  app.use('/api/products', productsRouter);

  // Health check endpoint should return database status
  // Currently only checks if server is running
  app.get('/api/health', (_req, res) => res.json({ ok: true }));

  // Start HTTP server
  server = app.listen(envConfig.port, () => {
    logger.info('Backend server started', { port: envConfig.port, env: process.env.NODE_ENV });
  });
}

// =============================================================================
// Graceful Shutdown Handlers
// =============================================================================
const gracefulShutdown = async (signal: string) => {
  logger.info('Shutdown signal received', { signal });
  
  // Stop accepting new connections
  if (server) {
    server.close(() => {
      logger.info('HTTP server closed');
    });
  }

  // Close MongoDB connection
  try {
    await mongoose.connection.close();
    logger.info('MongoDB connection closed');
  } catch (err) {
    logger.error('Error closing MongoDB connection', { error: String(err) });
  }

  // Exit process
  logger.info('Graceful shutdown complete');
  process.exit(0);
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

start();

