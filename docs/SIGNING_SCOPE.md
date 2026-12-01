# Assinatura do APK — histórico e próxima etapa

Os APKs `v0.1.x` foram protótipos Android de diagnóstico assinados com uma chave de release. Eles não contêm Chromium/Ash e não representam o porte solicitado.

O workflow atual não compila nem publica APK: valida apenas scripts/fontes do porte ChromiumOS/Ash. Portanto os quatro GitHub Secrets de assinatura não são consumidos por esse workflow nesta fase.

Quando houver um APK hospedeiro real, o fluxo de lançamento deverá:
- Usar a chave de release permanente armazenada nos GitHub Secrets;
- Preservar o `applicationId` escolhido para o produto e o mesmo certificado em todas as atualizações;
- Assinar V1/V2/V3 e gerar o arquivo complementar V4 `.idsig` se a cadeia de instalação exigir;
- Verificar a assinatura e instalar/testar no Infinix X6882 antes de publicar.

Não usar a chave Android para assinar kernel, firmware, imagens de VM ou partições AVB. Não publicar novamente uma Activity de diagnóstico como se fosse o sistema ChromeOS Mobile.