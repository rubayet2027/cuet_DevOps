# =============================================================================
# Backend Production Dockerfile
# =============================================================================
# Multi-stage build for optimized production image
# - Stage 1 (builder): Install deps + compile TypeScript
# - Stage 2 (runner): Minimal runtime with production deps only
#
# Best Practices Applied:
# ✓ Multi-stage build for smaller image size
# ✓ Non-root user for security
# ✓ Production dependencies only
# ✓ Layer caching optimization
# ✓ Health check included
# ✓ Proper signal handling with tini
# =============================================================================

# -----------------------------------------------------------------------------
# Stage 1: Builder - Install dependencies and build TypeScript
# -----------------------------------------------------------------------------
FROM node:18-alpine AS builder

# Add labels for image metadata
LABEL maintainer="CUET CSE Fest DevOps Team"
LABEL stage="builder"

WORKDIR /app

# Install build dependencies for native modules (if needed)
RUN apk add --no-cache --virtual .build-deps python3 make g++

# Copy package files first (better layer caching)
COPY package*.json ./

# Install ALL dependencies (including devDependencies for building)
RUN npm ci --include=dev 2>/dev/null || npm install

# Copy source code
COPY tsconfig.json ./
COPY src ./src

# Build TypeScript to JavaScript
RUN npm run build

# Remove build dependencies to reduce intermediate image size
RUN apk del .build-deps

# -----------------------------------------------------------------------------
# Stage 2: Runner - Minimal production image
# -----------------------------------------------------------------------------
FROM node:18-alpine AS runner

# Add labels for image metadata
LABEL maintainer="CUET CSE Fest DevOps Team"
LABEL version="1.0.0"
LABEL description="Backend API service for CUET ecommerce platform"

# Install tini for proper signal handling and curl for health checks
RUN apk add --no-cache tini curl

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install ONLY production dependencies
RUN npm ci --only=production --ignore-scripts 2>/dev/null || npm install --only=production --ignore-scripts \
    && npm cache clean --force \
    && rm -rf /tmp/*

# Copy built application from builder stage
COPY --from=builder /app/dist ./dist

# Create non-root user for security
RUN addgroup -g 1001 -S nodejs \
    && adduser -S nodejs -u 1001 -G nodejs \
    && chown -R nodejs:nodejs /app

# Set environment variables
ENV NODE_ENV=production
ENV BACKEND_PORT=3847

# Switch to non-root user
USER nodejs

# Expose the internal port (not published to host in compose)
EXPOSE 3847

# Health check - verifies the service is responding
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:3847/api/health || exit 1

# Use tini as init system for proper signal handling
ENTRYPOINT ["/sbin/tini", "--"]

# Start the application
CMD ["node", "dist/index.js"]
