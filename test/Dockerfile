FROM mcr.microsoft.com/playwright:v1.48.0-jammy

# .NET 8 SDK para el verificador C#
RUN apt-get update && apt-get install -y wget gnupg ca-certificates \
 && wget https://packages.microsoft.com/config/ubuntu/22.04/packages-microsoft-prod.deb -O /tmp/packages-microsoft-prod.deb \
 && dpkg -i /tmp/packages-microsoft-prod.deb \
 && apt-get update && apt-get install -y dotnet-sdk-8.0 \
 && rm -rf /var/lib/apt/lists/* /tmp/packages-microsoft-prod.deb

WORKDIR /test
COPY run-all.sh /test/run-all.sh
RUN chmod +x /test/run-all.sh

# (Opcional) si quieres cachear deps de E2E:
WORKDIR /test/e2e
COPY e2e/package*.json ./
RUN npm ci || true

WORKDIR /test
CMD ["/bin/bash", "-lc", "/test/run-all.sh"]
