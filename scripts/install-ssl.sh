apt install certbot
certbot certonly --standalone \
  -d api.saippuakivikauppias.com \
  -d webui.saippuakivikauppias.com