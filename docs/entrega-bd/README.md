# Entregas de Banco de Dados — histórico e E1 atual

Esta pasta mantém artefatos de mais de uma etapa acadêmica. Não misture os arquivos E2 com a entrega E1 atual do Grupo 5.

## E1 — Grupo 5 (07/12/2026)

- [Documentação E1](../banco-de-dados-I-E1.md)
- [Instruções e distinção dos bancos](E1_Grupo5_LEIA-ME.md)
- [Sete consultas DQL normalizadas](E1_Grupo5_Consultas.sql)
- [Verificação da ausência dos cinco atributos derivados](E1_Grupo5_Verificar_Derivados.sql)
- Script consolidado DDL + DML + DQL: distribuído como `E1_Grupo5_BD.sql` no pacote final `E1_Grupo5_Entrega_Final.zip`, pois inclui o dump integral e os dados de demonstração.

A base acadêmica é `PI2_E1_GRUPO5`, executada em MariaDB e separada do banco operacional `PI2`. Não execute o script E1 sobre `PI2`.

## E2 — arquivos históricos

Os arquivos `E2_Grupo5_BD.sql` e `E2_Grupo6_BD.sql` correspondem à etapa E2 e à estrutura operacional anterior. Eles preservam os atributos derivados armazenados no banco operacional e **não** representam a versão normalizada da E1. Não use esses arquivos como script da entrega E1.
