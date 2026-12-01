# Statuso real da implementação

## Concluído nesta reorganização

- [x] Reposicionar o projeto como APK Android hospedeiro, não firmware que inicializa o telefone.
- [x] Preservar os três repositórios de referência sob `upstream/`.
- [x] Criar o módulo Gradle `:app` com Activity Android nativa em Java.
- [x] Criar diagnóstico de fabricante/modelo, Android, ABI, touchscreen, armazenamento e possíveis nós de virtualização.
- [x] Criar contrato `GuestRuntimeController` para não misturar interface com o backend.
- [x] Separar a documentação do kernel Android hospedeiro, Linux convidado e interface ChromiumOS/Ash.
- [x] Desativar a antiga rotina que tratava o X6882 como uma placa ChromiumOS inicializável diretamente.
- [x] Preparar um workflow manual de compilação do APK de depuração.

## Ainda pendente — não declarar como funcional

- [ ] Executar o build Android e confirmar o APK.
- [ ] Instalar o APK no Infinix HOT 50 e analisar o diagnóstico real.
- [x] Registrar uma estratégia rootless como primeira prova de conceito; VM acelerada fica opcional e depende de acesso real a KVM/GenieZone.
- [ ] Executar o protótipo rootless e medir ptrace, syscalls, rede, armazenamento e limites SELinux no X6882.
- [ ] Iniciar uma distribuição Linux ARM64 mínima e testar terminal, rede, armazenamento e áudio.
- [ ] Integrar o transporte gráfico nativo entre o ambiente Linux e a Activity.
- [ ] Compilar e executar Chromium/Ash em modo Linux-ChromeOS para ARM64.
- [ ] Integrar e validar toque, teclado, mouse, clipboard, tablet mode e telas externas.
- [ ] Testar consumo de RAM, armazenamento, temperatura, bateria e suspensão.
- [ ] Preparar instalação/download separado da imagem convidada e atualização segura.
- [ ] Configurar a chave de release permanente antes de distribuir APK atualizável.

## Resultado desta fase

A estrutura de projeto e o caminho de compilação Android estão preparados. O APK completo com desktop ChromiumOS/Ash **não está pronto** e não foi gerado nesta fase. A próxima validação indispensável é no próprio X6882, porque o acesso ao hypervisor e à aceleração gráfica depende do firmware e das permissões reais do aparelho.
