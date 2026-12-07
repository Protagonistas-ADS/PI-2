> **Procedimento específico da E1 — Grupo 5 (07/12/2026):** para gerar/validar o dump acadêmico, selecione o schema `PI2_E1_GRUPO5`, não o banco operacional `PI2`. O nome adotado no pacote é `E1_Grupo5_Dump_MariaDB.sql`. A cópia compatível com MySQL foi adaptada estaticamente e não foi restaurada em uma instância MySQL. O restante deste guia é genérico/histórico e deve ser interpretado com essa distinção.

---

# Exportar o dump do PI2 pelo DBeaver

Este guia descreve como gerar o arquivo SQL completo exigido na atividade de Banco de Dados I, usando o DBeaver no Linux/Fedora.

## 1. Conferir o banco e o conteúdo

1. Abra o DBeaver e conecte-se ao banco usado para a atividade.
2. No navegador de bancos, confirme que o banco/schema selecionado é `PI2`.
3. Antes de exportar, confira que o banco contém as oito tabelas e os dados de demonstração.
4. Não faça a exportação a partir de um banco com dados reais de clientes. O arquivo acadêmico deve conter somente dados fictícios do `seed.sql`.

## 2. Abrir a ferramenta de dump

1. No painel **Database Navigator**, expanda a conexão.
2. Localize o banco/schema `PI2` (não selecione uma tabela isolada).
3. Clique com o botão direito em `PI2`.
4. Escolha **Tools → Dump database**.
5. Na tela de seleção, marque o banco completo e todas as tabelas; avance para a configuração.

O DBeaver utiliza o cliente nativo do banco (`mysqldump` ou `mariadb-dump`) para executar essa operação. Essa ferramenta é diferente de **Export Data**, que exporta tabelas ou resultados de consultas para formatos de intercâmbio.

## 3. Configurar a exportação

Na tela **Export configuration**, use estas opções:

| Opção | Configuração recomendada | Motivo |
|---|---|---|
| Execution Method | Online backup in single transaction, se disponível e se as tabelas forem InnoDB; caso contrário, Normal (no locks) | Produz uma cópia consistente sem bloquear as tabelas durante toda a operação |
| No CREATE statements | Desmarcado | O dump precisa incluir a estrutura das tabelas |
| Structure only | Desmarcado | O dump precisa incluir os dados, além da estrutura |
| Add DROP statements | Opcional; pode ficar marcado para facilitar uma restauração limpa | Inclui DROP antes da recriação das tabelas |
| Extended inserts | Pode permanecer no padrão | Agrupa linhas em comandos INSERT |
| Output folder | Escolha uma pasta conhecida, por exemplo `~/Documentos/PI-2/entrega-bd/` | Facilita localizar o arquivo |
| File name | `E2_GrupoX_BD.sql` | Nome sugerido pelo guia do professor |

Substitua `GrupoX` pelo identificador usado pela equipe. O ponto essencial é manter **No CREATE statements** e **Structure only** desmarcados para obter estrutura e dados.

Clique em **Start** e aguarde a mensagem de conclusão. O arquivo será salvo na pasta indicada.

## 4. Se o DBeaver informar que o cliente local não está configurado

No Fedora, abra um terminal e consulte:

```bash
command -v mysqldump
command -v mariadb-dump
```

- Se estiver conectado a MySQL, utilize o cliente MySQL (`mysqldump`).
- Se estiver conectado a MariaDB, utilize o cliente MariaDB (`mariadb-dump`). Em algumas instalações, o pacote também fornece o comando compatível `mysqldump`.

No DBeaver, abra **Edit Connection** (atalho F4), procure a opção **Local Client** na aba de conexão e selecione o cliente correspondente. Também é possível usar o botão **Local Client** dentro do assistente de dump.

Em Linux, se o executável estiver em `/usr/bin/mysqldump` ou `/usr/bin/mariadb-dump`, o diretório de instalação normalmente é `/usr`, que contém a pasta `bin`. Se o comando não existir, não escolha um caminho aleatório: instale o cliente compatível com o servidor e repita a localização.

## 5. Conferir o arquivo gerado

Antes de entregar:

1. Confirme que o arquivo `E2_GrupoX_BD.sql` existe e não está vazio.
2. Abra-o como texto e confira se aparecem comandos `CREATE TABLE` e `INSERT INTO`.
3. Confirme que aparecem as oito tabelas do PI2.
4. Verifique se o dump foi feito depois de executar a versão atual do `schema.sql` e do `seed.sql`.
5. Preserve o arquivo e envie-o no Teams junto do relatório final, conforme o guia da disciplina.

## 6. Teste de restauração (recomendado)

O melhor teste do dump é restaurá-lo em um banco de teste separado ou em uma instância descartável do MySQL/MariaDB. Não faça esse teste sobre o banco que contém seus dados de trabalho.

Após restaurar, confira a existência das oito tabelas e execute algumas consultas de leitura, incluindo as consultas do arquivo `backend/src/database/consultas.sql`.

## Observação importante

O dump é uma fotografia do banco físico no momento da exportação. Ele não substitui o arquivo acadêmico `E2_GrupoX_BD.sql` que reúne DDL, DML e DQL preparado pela equipe; o professor solicita ambos: o script completo e o dump exportado pelo Workbench/DBeaver. Se a equipe usar DBeaver, mantenha o dump nativo completo e confirme que o professor aceita essa ferramenta para a exportação.
