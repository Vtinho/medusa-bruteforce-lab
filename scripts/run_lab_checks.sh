#!/usr/bin/env bash
set -euo pipefail

target="${1:-192.168.56.101}"

if [[ ! "$target" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
  printf 'Erro: informe um IPv4 do laboratório no bloco 192.168.56.0/24.\n' >&2
  exit 1
fi

IFS='.' read -r octet1 octet2 octet3 octet4 <<< "$target"
for octet in "$octet1" "$octet2" "$octet3" "$octet4"; do
  if (( 10#$octet > 255 )); then
    printf 'Erro: endereço IPv4 inválido.\n' >&2
    exit 1
  fi
done

if (( 10#$octet1 != 192 || 10#$octet2 != 168 || 10#$octet3 != 56 || 10#$octet4 < 1 || 10#$octet4 > 254 )); then
  printf 'Erro: por segurança, o alvo deve ser um host entre 192.168.56.1 e 192.168.56.254.\n' >&2
  exit 1
fi

if ! command -v nmap >/dev/null 2>&1; then
  printf 'Erro: nmap não encontrado. Instale-o na VM de laboratório antes de continuar.\n' >&2
  exit 1
fi

printf 'Verificando serviços comuns em %s (rede Host-Only do laboratório)...\n' "$target"
nmap -sV -p 21,80,445 "$target"

cat <<'EOF'

Referências de estudo (não executadas):
- FTP: cenário de auditoria de credenciais fictícias no serviço de laboratório.
- SMB: cenário de password spraying com uma senha de teste por conta fictícia.
- DVWA: cenário de análise de autenticação no formulário web, usando somente a instância local.

Este script não invoca o Medusa nem tenta autenticar. Analise logs e alertas
do serviço/SIEM para avaliar detecção e resposta.
EOF
