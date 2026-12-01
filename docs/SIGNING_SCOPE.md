# Assinatura do aplicativo Android

O APK será assinado com uma identidade Android própria do aplicativo. Para que uma atualização seja instalada por cima da versão anterior, todas as versões distribuídas precisam usar a mesma chave de assinatura e manter o mesmo `applicationId`.

O workflow inicial de preparação gera um APK de depuração para validação. Ele **não** representa uma chave de lançamento permanente. Antes de distribuir uma versão de atualização, a chave de release deverá ser fornecida por GitHub Secrets e usada sem imprimir senha, keystore ou material privado nos logs.

Segredos de assinatura de APK não assinam kernel, firmware, imagem de VM, ChromiumOS ou partições AVB. Não reutilize uma chave Android como chave de boot.

O repositório não deve inventar nem regenerar uma chave de atualização desconhecida. Se houver uma chave de release já usada por uma instalação existente, é necessário recuperar exatamente essa chave antes de publicar uma atualização compatível.
