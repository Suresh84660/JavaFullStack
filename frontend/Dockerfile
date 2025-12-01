FROM node:18 AS build
WORKDIR /app
COPY package.json package-lock.json* ./
COPY . ./
RUN npm ci --silent && npm run build

FROM nginx:stable-alpine
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]