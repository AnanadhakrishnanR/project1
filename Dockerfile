# Start from a small official Node.js image
FROM node:24-alpine

# Create and move into the app folder inside the container
WORKDIR /app

# Copy only package.json first so Docker can cache the npm install step
COPY app/package*.json ./

# Install only production dependencies
RUN npm install --omit=dev

# Copy the rest of the app code
COPY app/ .

# Document that the app listens on port 3000
EXPOSE 3000

# Run as the built-in non-root user for safety
USER node

# Default command that starts the app
CMD ["node", "app.js"]
