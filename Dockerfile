# Dockerfile for Proca Widget Application
# Multi-stage build for optimized production and development images

# Base stage with Node.js
FROM node:20.12.2-alpine AS base
WORKDIR /app

# Install dependencies needed for node-gyp and native modules
RUN apk add --no-cache \
    python3 \
    make \
    g++ \
    git

# Dependencies stage
FROM base AS dependencies
COPY package.json package-lock.json ./
RUN npm ci --only=production && \
    cp -R node_modules /prod_node_modules && \
    npm ci

# Development stage
FROM base AS development
COPY --from=dependencies /app/node_modules ./node_modules
COPY . .

# Expose port for development server
EXPOSE 3000

# Default command for development
CMD ["npm", "run", "start"]

# Build stage
FROM dependencies AS build
COPY . .
RUN npm run build

# Production stage with nginx
FROM nginx:alpine AS production

# Copy built assets from build stage
COPY --from=build /app/d /usr/share/nginx/html
COPY --from=build /app/public /usr/share/nginx/html/public

# Copy custom nginx config if needed
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]

# Worker stage (for background processes)
FROM base AS worker
COPY --from=dependencies /prod_node_modules ./node_modules
COPY . .

CMD ["node", "./bin/subscription.js"]
