FROM nginx:alpine
COPY src/ /usr/share/nginx/html
COPY cfg/conf.d/default.conf /etc/nginx/conf.d/default.conf
COPY cfg/nginx.conf /etc/nginx/nginx.conf
