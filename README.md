# medusa-bruteforce-lab

Laboratório educacional para documentar a detecção e a defesa contra tentativas
de força bruta e password spraying. O foco do projeto é Blue Team: observar
eventos de autenticação, criar hipóteses de detecção e avaliar controles
defensivos em um ambiente descartável.

## Aviso ético e escopo

Use este material exclusivamente em máquinas virtuais próprias, isoladas e
autorizadas. A topologia recomendada é Kali Linux como estação de análise e
Metasploitable 2 e/ou DVWA como alvos intencionalmente vulneráveis, executados
no VirtualBox em uma rede **Host-Only**, sem encaminhamento para a rede externa.
Use somente as listas fictícias deste repositório; nunca use credenciais reais.

O script de apoio valida que o endereço está em `192.168.56.0/24` e executa
somente uma identificação de serviço Nmap nas portas selecionadas. Ele não
executa tentativas de autenticação. As referências a FTP, SMB e DVWA abaixo são
descrições de cenários para análise defensiva, não comandos de ataque.

## Topologia simulada

```text
VirtualBox — rede Host-Only 192.168.56.0/24
┌──────────────────────┐       ┌─────────────────────────────┐
│ Kali Linux           │───────│ Metasploitable 2 e/ou DVWA   │
│ estação de análise   │       │ serviços de laboratório     │
└──────────────────────┘       └─────────────────────────────┘
```

Mantenha as VMs sem adaptador em modo bridge e sem exposição à Internet.
Registre os endereços atribuídos e confirme que pertencem à rede Host-Only
antes de iniciar qualquer observação.

## Estrutura

```text
medusa-bruteforce-lab/
├── .gitignore
├── README.md
├── scripts/
│   └── run_lab_checks.sh
└── wordlists/
    ├── passwords_lab.txt
    └── users_lab.txt
```

As wordlists são curtas e compostas por valores fictícios para uso documental
no laboratório; não são destinadas a contas ou serviços reais.

## Cenários de estudo

1. **Descoberta com Nmap:** identificar versões dos serviços nas portas FTP
   (21), HTTP (80) e SMB (445) do host isolado, e registrar quais serviços
   deveriam estar ativos.
2. **FTP:** revisar os registros de autenticação do serviço e identificar
   padrões de falhas concentradas por conta ou origem. Correlacionar eventos
   com alertas e controles de bloqueio.
3. **Formulário web no DVWA:** estudar os eventos de autenticação da instância
   local e verificar se falhas repetidas geram telemetria útil, limitação de
   taxa e alertas. Mantenha a instância e os dados de teste descartáveis.
4. **Password spraying em SMB:** avaliar, a partir de logs e eventos
   controlados, como detectar uma mesma senha tentada em várias contas, em vez
   de muitas senhas contra uma única conta. Não use credenciais reais.

### Verificação de serviços

Na VM Kali, com o Nmap instalado, execute o script somente para um endereço da
rede Host-Only `192.168.56.0/24`:

```bash
bash scripts/run_lab_checks.sh
# ou informe o IP da VM de laboratório:
bash scripts/run_lab_checks.sh 192.168.56.101
```

O script executa `nmap -sV` apenas nas portas 21, 80 e 445. Ele recusa
endereços fora do bloco Host-Only documentado e imprime os cenários de
autenticação como referências não executáveis; nenhuma tentativa de login é
feita por ele.

## Prevenção, detecção e mitigação

- **MFA:** habilite autenticação multifator onde disponível, especialmente em
  acessos administrativos e remotos.
- **Políticas de senha:** exija senhas únicas e resistentes a adivinhação,
  bloqueie senhas conhecidas como comprometidas e evite reutilização.
- **Rate limiting e Fail2Ban:** limite tentativas e aplique atrasos ou bloqueios
  proporcionais, considerando mecanismos seguros de recuperação para evitar
  negação de serviço por bloqueios abusivos.
- **Hardening de serviços:** desative serviços e contas padrão desnecessários,
  remova credenciais de exemplo, aplique atualizações e restrinja acesso a FTP,
  SMB e interfaces administrativas.
- **Segmentação de rede:** mantenha os alvos de prática isolados em Host-Only;
  em produção, restrinja comunicações entre segmentos e limite a exposição dos
  serviços ao mínimo necessário.
- **Monitoramento em SIEM e logs:** centralize logs de autenticação de sistema,
  aplicação e rede. Investigue picos de falhas, muitas contas atingidas por
  uma origem, tentativas distribuídas e autenticações bem-sucedidas após falhas.
  Preserve horário sincronizado e contexto suficiente para correlação.

## Checklist de observação Blue Team

- Os logs registram horário, usuário, origem, serviço e resultado da tentativa?
- Um aumento de falhas ou tentativas contra várias contas gera alerta?
- Há distinção observável entre força bruta e password spraying?
- Os controles de limitação e bloqueio são eficazes sem bloquear usuários
  legítimos de forma desproporcional?
- O procedimento de resposta inclui validação do alerta, contenção,
  preservação de evidências e recuperação segura?

Reverta as VMs para snapshots limpos ao concluir e descarte quaisquer dados de
teste que não sejam necessários para o relatório educacional.
