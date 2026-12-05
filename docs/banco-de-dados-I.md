# Banco de Dados I — Documentação do PI-2

> **Versão de trabalho para revisão acadêmica — 05/12/2026.** Este documento organiza a documentação do banco da S Ferraretto para a disciplina Banco de Dados I. A análise de normalização é preliminar e sinaliza decisões que precisam ser validadas antes de alterar o banco físico.

## 1. Identificação do projeto

| Campo | Informação |
|---|---|
| Instituição | FATEC Indaiatuba |
| Curso | Análise e Desenvolvimento de Sistemas |
| Disciplina | Banco de Dados I |
| Professor | Marlon Palata Fanger Rodrigues |
| Projeto | Projeto Integrador II (PI-2) |
| Grupo | Protagonistas ADS |
| Empresa atendida | S Ferraretto |
| Razão social | Ferraretto Comércio e Consultoria Empresarial LTDA |
| Localização | Salto — SP |
| Integrantes | Yuri Tavares; Antonio Miguel Souza Marques; Gustavo Henrique Teles; Davi Aurélio de Pontes Lopes; Henrique Domingues |

### 1.1 Contexto e problema

O PI-2 é um sistema desenvolvido para uma empresa real que comercializa paletes de madeira. O levantamento de requisitos considerou entrevista com o proprietário e visita ao armazém.

O cenário identificado envolvia divulgação limitada, pedidos recebidos por canais de comunicação e controle de estoque pouco centralizado. O banco de dados dá suporte ao catálogo de produtos, aos pedidos dos clientes, ao acompanhamento do pedido, ao controle de movimentações de estoque, ao registro das vendas e ao histórico de notas demonstrativas.

As notas armazenadas pelo PI-2 são **demonstrativas e não possuem validade fiscal**. A emissão fiscal oficial permanece fora do sistema e é realizada separadamente pela empresa.

## 2. Escopo do banco de dados

### 2.1 Dentro do escopo

- Cadastro de usuários, diferenciando clientes e administradores.
- Cadastro e disponibilidade dos produtos comercializados.
- Registro de pedidos e seus itens, preservando o preço praticado no momento do pedido.
- Acompanhamento dos estados do pedido.
- Registro de entradas e saídas de estoque, com produto, quantidade, motivo e vínculos de origem/responsabilidade quando existentes.
- Registro de venda quando o pedido é entregue.
- Registro de notas demonstrativas vinculadas às vendas e de seus itens.
- Consulta do histórico necessário à operação administrativa.

### 2.2 Fora do escopo nesta versão

- Cadastro de telefones e endereços: as tabelas telefone e endereco aparecem apenas como planejamento comentado no schema.sql e não fazem parte do banco físico atual.
- Frete, transportadoras e entrega ao endereço do cliente: o fluxo atual considera retirada na empresa.
- Compras de fornecedores e contas a pagar.
- Integração financeira ou processamento de pagamentos.
- Emissão fiscal oficial e integração direta com o Emitte.
- Cotação de produtos: o módulo foi removido da versão atual do PI-2.

### 2.3 Limites do escopo

A aplicação registra venda e nota demonstrativa após a entrega do pedido. Isso não significa que o banco emita uma nota fiscal oficial. Os números NF-DEMO e o PDF local são exclusivamente demonstrativos.

## 3. Artefatos e fontes consultadas

| Artefato | Finalidade | Situação |
|---|---|---|
| backend/src/database/schema.sql | DDL do banco físico atual | Presente no repositório |
| backend/src/database/seed.sql | Dados de demonstração | Presente no repositório |
| backend/src/database/consultas.sql | Consultas DQL individuais | Presente no repositório |
| docs/entrega-bd/E2_ProtagonistasADS_BD.sql | Arquivo consolidado com DDL + DML + DQL | Presente no repositório; precisa de execução final no banco de teste |
| docs/guia-exportacao-dump-dbeaver.md | Passos para gerar o dump nativo | Presente no repositório |
| docs/diagramas.md | Diagramas Mermaid e descrição do modelo atual | Presente no repositório |
| palletC_FINAL.brM3 | Modelo conceitual editável do grupo | Recebido; manter em docs/referencias/modelos-brmodelo/ |
| palletL_FINAL.brM3 | Modelo lógico-relacional editável do grupo | Recebido com os atributos derivados removidos; manter em docs/referencias/modelos-brmodelo/ |
| MER-Conceitual.pdf | Exportação do modelo conceitual pelo brModelo 3 | PDF recebido e conferido visualmente; manter junto do arquivo .brM3 |
| Modelo-Logico.pdf | Exportação do modelo lógico pelo brModelo 3 | PDF recebido e conferido visualmente; manter junto do arquivo .brM3 |
| Capturas das consultas | Evidências dos sete SELECTs executados no DBeaver | Recebidas; organizar em docs/prints/banco-de-dados/ |
| E2_GrupoX_BD_Dump.sql | Dump nativo com estrutura e dados | Gerar pelo DBeaver; enviar no Teams e guardar uma cópia da entrega |

Os arquivos .brM3 são os artefatos editáveis do brModelo 3 fornecidos pelo grupo. Os dois PDFs foram exportados diretamente pelo programa e conferidos visualmente: cada um contém uma página, com o diagrama legível. Para versionamento, manter os dois arquivos editáveis e os PDFs na pasta `docs/referencias/modelos-brmodelo/`, com os nomes `MER-Conceitual.pdf` e `Modelo-Logico.pdf`. As capturas de resultados DQL recebidas devem ser organizadas em `docs/prints/banco-de-dados/`. A equipe decidiu não alterar o MER conceitual para marcar atributos derivados; o ajuste feito foi no modelo lógico, retirando os atributos que o guia manda excluir.

## 4. Modelo relacional implementado

O banco PI2 utiliza oito tabelas. As chaves primárias identificam cada registro; as chaves estrangeiras mantêm os vínculos entre as entidades.

| Tabela | Finalidade |
|---|---|
| usuario | Clientes e administradores do sistema |
| produto | Produtos do catálogo e dados operacionais |
| pedido | Pedido realizado por um cliente |
| pedido_item | Produtos e quantidades que compõem um pedido |
| venda | Venda originada de um pedido entregue |
| nota | Histórico de notas demonstrativas vinculadas a uma venda |
| nota_item | Produtos e quantidades que compõem uma nota demonstrativa |
| movimentacao_estoque | Histórico de entradas e saídas de produtos |

### 4.1 Relacionamentos

| Relacionamento | Cardinalidade implementada | Implementação |
|---|---|---|
| Usuario — Pedido | Um usuário pode fazer vários pedidos; cada pedido referencia um usuário | pedido.cliente_id |
| Pedido — Pedido_Item | Um pedido possui itens; cada item pertence a um pedido | pedido_item.pedido_id |
| Produto — Pedido_Item | Um produto pode aparecer em vários itens de pedido | pedido_item.produto_id |
| Pedido — Venda | Um pedido pode gerar no máximo uma venda; a venda pertence a um pedido | venda.pedido_id é UNIQUE |
| Venda — Nota | Uma venda pode ter registros de nota no histórico | nota.venda_id |
| Nota — Nota_Item | Uma nota possui itens; cada item pertence a uma nota | nota_item.nota_id |
| Produto — Nota_Item | Um produto pode aparecer em vários itens de nota | nota_item.produto_id |
| Produto — Movimentacao_Estoque | Um produto pode ter várias movimentações | movimentacao_estoque.produto_id |
| Pedido — Movimentacao_Estoque | Uma movimentação pode ter um pedido de origem ou ser manual | movimentacao_estoque.pedido_id, opcional |
| Usuario — Movimentacao_Estoque | Uma movimentação pode registrar o usuário responsável | movimentacao_estoque.usuario_id, opcional |

As relações N:N entre Pedido e Produto e entre Nota e Produto são resolvidas, respectivamente, pelas tabelas associativas pedido_item e nota_item.

### 4.2 Especialização de usuário

No modelo conceitual fornecido pelo grupo, Usuario é especializado em Cliente e Administrador. No modelo relacional e no banco físico atual, essa especialização é representada por uma única tabela usuario e pelo atributo perfil, que aceita os valores cliente e administrador.

Essa decisão evita duplicar os atributos comuns aos dois perfis. A regra de que cada usuário possui exatamente um dos perfis permitidos é representada pelo ENUM do banco. A correspondência entre a especialização conceitual e o atributo perfil deve permanecer explícita na documentação do modelo.

## 5. Dicionário de dados

Os tipos e restrições abaixo refletem o schema.sql consultado em 03/12/2026. “NULL permitido” significa que a coluna não possui uma declaração NOT NULL no DDL atual.

### 5.1 Tabela usuario

| Atributo | Tipo / restrição | Descrição e justificativa |
|---|---|---|
| id | INT, PK, AUTO_INCREMENT | Identificador numérico único do usuário. |
| nome | VARCHAR(255), NOT NULL | Nome ou identificação da pessoa/empresa; texto de tamanho variável. |
| email | VARCHAR(255), NOT NULL, UNIQUE | E-mail utilizado para identificação e acesso; UNIQUE impede duplicidade. |
| senha | VARCHAR(255), NOT NULL | Armazena o hash da senha, não a senha em texto puro; tamanho permite armazenar o hash. |
| perfil | ENUM('cliente','administrador'), NOT NULL | Restringe os perfis aceitos pelo sistema. |
| criado_em | DATETIME, DEFAULT CURRENT_TIMESTAMP, NULL permitido | Data e hora de criação da conta. |

### 5.2 Tabela produto

| Atributo | Tipo / restrição | Descrição e justificativa |
|---|---|---|
| id | INT, PK, AUTO_INCREMENT | Identificador único do produto. |
| nome | VARCHAR(255), NOT NULL | Nome comercial do produto. |
| descricao | VARCHAR(255), NULL permitido | Descrição textual resumida do palete. |
| preco_unitario | DECIMAL(10,2), NOT NULL | Preço com duas casas decimais, adequado a valores monetários. |
| quantidade_estoque | INT, NOT NULL, DEFAULT 0 | Saldo operacional atualmente armazenado. É candidato a dado derivado, pois o histórico de movimentações também permite calcular o saldo. |
| imagem | VARCHAR(255), NULL permitido | Nome/caminho do arquivo de imagem do produto. |
| ativo | BOOLEAN, DEFAULT TRUE, NULL permitido | Indica se o produto está ativo no catálogo; desativar preserva o histórico. |

### 5.3 Tabela pedido

| Atributo | Tipo / restrição | Descrição e justificativa |
|---|---|---|
| id | INT, PK, AUTO_INCREMENT | Identificador único do pedido. |
| cliente_id | INT, NOT NULL, FK para usuario.id | Identifica o usuário que realizou o pedido. |
| status | ENUM('pendente','confirmado','pronto_retirada','entregue','cancelado'), NOT NULL, DEFAULT 'pendente' | Restringe os estados válidos do ciclo do pedido. |
| previsao_busca | DATETIME, NULL permitido | Data e hora pretendidas para retirada. |
| observacao | VARCHAR(500), NULL permitido | Recado opcional do cliente para a loja. |
| criado_em | DATETIME, DEFAULT CURRENT_TIMESTAMP, NULL permitido | Data e hora de criação do pedido. |

### 5.4 Tabela pedido_item

| Atributo | Tipo / restrição | Descrição e justificativa |
|---|---|---|
| id | INT, PK, AUTO_INCREMENT | Identificador único da linha do pedido. |
| pedido_id | INT, NOT NULL, FK para pedido.id | Identifica o pedido ao qual o item pertence; exclusão do pedido propaga para seus itens. |
| produto_id | INT, NOT NULL, FK para produto.id | Identifica o produto solicitado. |
| quantidade | INT, NOT NULL | Quantidade solicitada do produto. |
| preco_unitario | DECIMAL(10,2), NOT NULL | Preço praticado no momento do pedido, preservando o histórico mesmo que o preço atual mude. |
| subtotal | DECIMAL(10,2), NOT NULL | Valor armazenado atualmente; é calculável por quantidade × preço_unitario e precisa ser tratado na revisão de normalização. |

### 5.5 Tabela venda

| Atributo | Tipo / restrição | Descrição e justificativa |
|---|---|---|
| id | INT, PK, AUTO_INCREMENT | Identificador único da venda. |
| pedido_id | INT, NOT NULL, UNIQUE, FK para pedido.id | Pedido que originou a venda. UNIQUE impede mais de uma venda para o mesmo pedido. |
| valor_total | DECIMAL(10,2), NOT NULL | Total armazenado atualmente; pode ser obtido pela soma dos itens do pedido e precisa ser tratado na revisão de normalização. |
| data_venda | DATETIME, DEFAULT CURRENT_TIMESTAMP, NULL permitido | Data e hora do registro da venda. |

### 5.6 Tabela nota

| Atributo | Tipo / restrição | Descrição e justificativa |
|---|---|---|
| id | INT, PK, AUTO_INCREMENT | Identificador único do registro de nota. |
| venda_id | INT, NOT NULL, FK para venda.id | Identifica a venda relacionada. |
| numero | VARCHAR(30), NOT NULL, UNIQUE | Número identificador único; no projeto, utiliza o padrão demonstrativo NF-DEMO. |
| natureza_operacao | VARCHAR(100), DEFAULT 'Venda de mercadoria', NULL permitido | Descrição da natureza da operação. |
| valor_total | DECIMAL(10,2), NOT NULL | Total armazenado atualmente; pode ser obtido pela soma dos itens da nota e precisa ser tratado na revisão de normalização. |
| status | ENUM('emitida','cancelada'), NOT NULL, DEFAULT 'emitida' | Restringe os estados do registro demonstrativo. |
| link_pdf | VARCHAR(500), DEFAULT NULL | Caminho local ou endereço permitido para o PDF demonstrativo. |
| data_emissao | DATETIME, DEFAULT CURRENT_TIMESTAMP, NULL permitido | Data e hora de criação do registro. |

A tabela possui o índice idx_nota_venda sobre venda_id. A coluna venda_id não é UNIQUE, pois o histórico pode conter mais de um registro de nota para uma venda.

### 5.7 Tabela nota_item

| Atributo | Tipo / restrição | Descrição e justificativa |
|---|---|---|
| id | INT, PK, AUTO_INCREMENT | Identificador único da linha da nota. |
| nota_id | INT, NOT NULL, FK para nota.id | Identifica a nota à qual o item pertence; exclusão da nota propaga para seus itens. |
| produto_id | INT, NOT NULL, FK para produto.id | Identifica o produto descrito no item. |
| quantidade | INT, NOT NULL | Quantidade do produto na nota demonstrativa. |
| preco_unitario | DECIMAL(10,2), NOT NULL | Preço histórico aplicado ao item. |
| subtotal | DECIMAL(10,2), NOT NULL | Valor armazenado atualmente; é calculável por quantidade × preço_unitario e precisa ser tratado na revisão de normalização. |

### 5.8 Tabela movimentacao_estoque

| Atributo | Tipo / restrição | Descrição e justificativa |
|---|---|---|
| id | INT, PK, AUTO_INCREMENT | Identificador único da movimentação. |
| produto_id | INT, NOT NULL, FK para produto.id | Produto afetado pela movimentação. |
| pedido_id | INT, NULL permitido, FK para pedido.id | Pedido que originou a movimentação; NULL identifica movimentação sem pedido associado. |
| usuario_id | INT, NULL permitido, FK para usuario.id | Usuário responsável, quando informado. |
| tipo | ENUM('entrada','saida'), NOT NULL | Restringe o tipo de movimentação. |
| quantidade | INT, NOT NULL | Quantidade movimentada. |
| motivo | VARCHAR(255), NULL permitido | Motivo ou justificativa da movimentação. |
| data_mov | DATETIME, DEFAULT CURRENT_TIMESTAMP, NULL permitido | Data e hora do registro da movimentação. |

### 5.9 Justificativas gerais de tipos

- INT é utilizado para identificadores numéricos e quantidades inteiras.
- VARCHAR é utilizado para textos de tamanho variável, como nomes, e-mails, descrições e observações.
- DECIMAL(10,2) é utilizado para valores monetários, evitando a aproximação inerente a tipos de ponto flutuante.
- DATETIME registra data e hora de eventos do sistema.
- ENUM restringe campos a um conjunto conhecido de estados ou categorias.
- BOOLEAN representa o indicador de ativação do produto.
- Chaves estrangeiras utilizam INT para manter compatibilidade com os identificadores referenciados.

## 6. Análise preliminar de normalização

> **Atenção: esta seção ainda requer validação do grupo e alinhamento com o professor.** O guia da disciplina determina que atributos derivados sejam retirados do modelo lógico. O banco físico atual mantém alguns valores calculáveis por razões operacionais. Portanto, não se deve declarar que o modelo físico atual está integralmente em 3FN antes de resolver os pontos descritos abaixo.

### 6.1 Primeira forma normal (1FN)

Uma relação está na 1FN quando cada atributo guarda um valor atômico e não há grupos repetitivos ou listas dentro de uma única coluna.

Na estrutura atual, cada tabela possui colunas individuais. Os itens de pedidos e notas são registrados em tabelas próprias, em vez de serem armazenados como listas dentro de pedido ou nota. Os campos ENUM armazenam um único valor permitido por registro.

**Avaliação preliminar:** as oito tabelas atendem à organização esperada para 1FN, considerando a estrutura declarada no DDL.

### 6.2 Segunda forma normal (2FN)

A 2FN exige que cada atributo não-chave dependa da chave candidata inteira, sem dependência parcial de parte de uma chave composta.

As oito tabelas utilizam uma chave primária simples, formada por uma coluna id. Por isso, não há dependência parcial em relação a uma chave primária composta declarada.

Nas tabelas associativas pedido_item e nota_item, os identificadores substitutos simplificam a identificação de cada linha. Os vínculos com as entidades de origem permanecem registrados por chaves estrangeiras.

**Avaliação preliminar:** as tabelas atendem à condição estrutural de 2FN em relação às chaves primárias simples declaradas. A equipe ainda deve conferir se há chaves candidatas compostas ou regras de unicidade de negócio que devam ser declaradas no modelo.

### 6.3 Terceira forma normal (3FN)

A 3FN requer que os atributos não-chave dependam da chave, da chave inteira e de nada além da chave. O guia da disciplina também destaca que atributos derivados, como total de pedido, não devem ser armazenados como colunas do modelo lógico.

**Distinção adotada pelo grupo:** o professor solicitou a retirada dos atributos derivados do modelo lógico-relacional. O grupo decidiu manter o MER conceitual como estava, sem acrescentar notação de atributo derivado, e retirar os campos calculáveis do modelo lógico. A tabela abaixo registra os campos retirados do modelo lógico entregue.

| Tabela | Atributo a revisar | Motivo | Tratamento proposto para o modelo lógico |
|---|---|---|---|
| usuario | — | Não foi identificado atributo calculado na estrutura atual. | Manter os atributos atuais, sujeitos à revisão das dependências. |
| produto | quantidade_estoque | O saldo pode ser calculado pelas entradas e saídas de movimentacao_estoque. | Não representar o saldo como atributo derivado no modelo lógico; calcular a partir das movimentações. |
| pedido | — | Os atributos representam dados próprios do pedido. | Manter, sujeito à revisão das dependências. |
| pedido_item | subtotal | É calculável por quantidade × preco_unitario. | Retirar do modelo lógico normalizado. |
| venda | valor_total | É calculável pela soma dos itens do pedido que originou a venda. | Retirar do modelo lógico normalizado. |
| nota | valor_total | É calculável pela soma dos itens da nota. | Retirar do modelo lógico normalizado. |
| nota_item | subtotal | É calculável por quantidade × preco_unitario. | Retirar do modelo lógico normalizado. |
| movimentacao_estoque | — | Os atributos descrevem o evento de movimentação. | Manter, sujeito à revisão das dependências. |

Os atributos preco_unitario em pedido_item e nota_item não devem ser confundidos com subtotal. Eles preservam o preço histórico aplicado naquele pedido ou documento; não são simplesmente uma cópia do preço atual do produto.

### 6.4 Impacto no banco físico e no sistema

A análise acima identifica o que deve ser avaliado no modelo lógico, mas não autoriza remover colunas do banco físico sem adaptação da aplicação.

Atualmente:
- O back-end calcula e grava o subtotal dos itens.
- O registro de venda armazena valor_total.
- A nota demonstrativa armazena valor_total.
- O produto mantém quantidade_estoque, que é atualizada nas transações de estoque.
- Consultas e telas utilizam esses valores armazenados.

**Decisão adotada para preservar o sistema nesta etapa:** o modelo lógico acadêmico exclui os atributos derivados listados na seção 6.3, conforme a interpretação adotada pelo grupo para o guia do professor. O MER conceitual foi mantido sem alterações. O banco físico atual, porém, mantém esses campos como valores operacionais redundantes, atualizados pelo back-end durante as operações.

Essa separação precisa ser apresentada com transparência: a avaliação de 3FN do modelo lógico não significa que o DDL físico atual seja uma implementação estritamente normalizada. O DDL atual contém uma desnormalização controlada para preservar os fluxos e as consultas já implementados. Remover as colunas fisicamente exigiria adaptar services, repositories, tipos e telas, além de executar os testes de regressão de pedidos, estoque, vendas e notas.

**Nenhuma coluna foi removida do schema.sql nesta etapa.** Como os testes de regressão ainda não foram executados, preservar o banco físico é a opção de menor risco para a entrega atual. Se o professor exigir que o DDL físico também não armazene nenhum valor derivado, essa refatoração deverá ser uma etapa separada, com testes completos antes da entrega.

### 6.5 Conclusão preliminar

A estrutura apresenta separação adequada de entidades e utiliza tabelas associativas para os relacionamentos N:N. As tabelas também possuem identificadores simples e relações explícitas por chaves estrangeiras.

Os campos subtotal, valor_total e quantidade_estoque foram retirados do modelo lógico-relacional acadêmico. No banco físico atual, permanecem como redundância operacional documentada. Portanto, o modelo lógico apresentado exclui os atributos identificados como calculáveis, mas não devemos afirmar que o DDL físico atual está estritamente em 3FN.

### 6.6 Quadro-resumo por tabela do modelo lógico

O quadro considera o **modelo lógico-relacional revisado**, no qual os atributos calculáveis listados na seção 6.3 já foram retirados. A avaliação da 3FN é separada da implementação física atual, que mantém redundâncias operacionais.

| Tabela | 1FN | 2FN | 3FN | Justificativa resumida |
|---|---|---|---|---|
| usuario | Atende | Atende | Atende | Cada coluna armazena um valor atômico; a chave primária é simples; os dados descritivos dependem diretamente do id do usuário. O email também é uma chave candidata simples e única. |
| produto | Atende | Atende | Atende no modelo lógico | Os dados do produto são atômicos; a chave primária é simples; nome, descrição, preço, imagem e indicador ativo descrevem diretamente o produto. quantidade_estoque foi excluído do modelo lógico por ser calculável pelo histórico de movimentações. |
| pedido | Atende | Atende | Atende | Status, datas, observação e cliente são dados do pedido e dependem diretamente de seu identificador. Dados do cliente não são duplicados na tabela. |
| pedido_item | Atende | Atende | Atende no modelo lógico | Cada registro representa um item; a chave primária é simples; quantidade e preço histórico descrevem o item identificado. subtotal foi excluído por ser quantidade × preço_unitario. |
| venda | Atende | Atende | Atende no modelo lógico | Cada venda possui identificador próprio e pedido_id único; data_venda e pedido_id dependem da venda. valor_total foi excluído por ser obtido pela soma dos itens do pedido. |
| nota | Atende | Atende | Atende no modelo lógico | Os dados identificam um registro de nota demonstrativa; id e numero são chaves candidatas simples; os demais atributos descrevem esse registro. valor_total foi excluído por ser calculado a partir de nota_item. |
| nota_item | Atende | Atende | Atende no modelo lógico | Cada registro representa um item de nota; quantidade e preço histórico descrevem o item. subtotal foi excluído por ser quantidade × preço_unitario. |
| movimentacao_estoque | Atende | Atende | Atende | Cada linha registra um evento individual; a chave primária é simples; produto, pedido de origem, responsável, tipo, quantidade, motivo e data descrevem diretamente a movimentação. |

**Critério da 2FN:** as tabelas utilizam chaves primárias simples (`id`), portanto não há dependência parcial de parte de uma chave primária composta. As chaves alternativas atualmente declaradas também são simples (`usuario.email`, `venda.pedido_id` e `nota.numero`).

**Critério da 3FN:** após a retirada dos atributos calculáveis do modelo lógico, os demais atributos não-chave descrevem diretamente a entidade identificada pela chave. Os relacionamentos com outras entidades são representados por FKs, sem copiar para a tabela atributos descritivos dessas entidades.

Este quadro registra a análise adotada para a entrega. A conclusão depende da manutenção das regras de negócio e das chaves declaradas nos modelos.

## 7. Dados de teste existentes

Contagem dos comandos INSERT do seed.sql consultado em 05/12/2026:

| Tabela | Registros no seed |
|---|---:|
| usuario | 8 |
| produto | 5 |
| pedido | 15 |
| pedido_item | 19 |
| venda | 6 |
| nota | 7 |
| nota_item | 10 |
| movimentacao_estoque | 24 |

O guia solicita no mínimo cinco registros por tabela principal. O seed foi complementado com um quinto registro: “Palete de Plástico (inativo — teste)”, marcado como inativo, sem estoque e com preço zero. Esse registro é explicitamente fictício e não representa um produto comercial da S Ferraretto, que comercializa somente os três paletes de madeira ativos. Ele existe apenas como dado de teste acadêmico; caso o professor exija que todos os registros representem itens reais do negócio, essa exceção deve ser informada.

Os usuários e empresas cadastrados no seed são fictícios e destinados exclusivamente a testes. Os produtos ativos e os preços de demonstração devem ser conferidos com os dados comerciais vigentes antes da entrega.

### 7.1 Dump gerado e inspeção

Em 05/12/2026, a equipe recriou o banco de teste executando `schema.sql` e `seed.sql` no Fedora com MariaDB e gerou `E2_ProtagonistasADS_Dump.sql` pelo cliente nativo MariaDB.

O arquivo enviado para revisão foi inspecionado estaticamente e contém:
- Criação do banco `PI2`.
- DDL das oito tabelas.
- INSERTs nas oito tabelas.
- As mesmas quantidades de registros listadas na tabela da seção 7.
- Tabelas InnoDB e chaves estrangeiras.

**Compatibilidade:** o dump original identifica MariaDB 12.3.4 e utiliza a collation `utf8mb4_uca1400_ai_ci`, específica da família MariaDB. Foi gerada uma cópia adaptada chamada `E2_ProtagonistasADS_Dump_Compat_MySQL.sql`: as nove ocorrências da collation foram substituídas por `utf8mb4_unicode_ci`, suportada pelo MySQL 8 e pelo MariaDB, e as diretivas especiais exclusivas do MariaDB foram removidas. Os dados e as oito definições de tabela foram preservados. A collation substituta utiliza regras de comparação/ordenação diferentes das regras UCA 14 do dump original, mas não altera o texto armazenado.

A cópia adaptada foi validada estaticamente: contém oito CREATE TABLE, oito blocos INSERT e as mesmas quantidades de registros do seed. **Ainda não foi restaurada em uma instância MySQL**, portanto é uma cópia preparada para ampliar a compatibilidade, não uma restauração MySQL certificada. A equipe pode continuar utilizando Fedora e MariaDB; não é necessário instalar MySQL para gerar ou guardar essa cópia.

## 8. Pendências para concluir a entrega

- Incluir os dois arquivos .brM3 e os dois PDFs recebidos na pasta docs/referencias/modelos-brmodelo/ do repositório.
- Preservar o MER conceitual sem alterações, conforme decisão do grupo.
- Preservar a versão revisada do modelo lógico, que já retira os campos calculáveis identificados na seção 6.3.
- Revisar com o grupo o quadro de 1FN, 2FN e 3FN por tabela (seção 6.6), confirmando as dependências funcionais e as chaves candidatas descritas.
- Banco de teste recriado com schema.sql e seed.sql atualizados; a consulta 7 foi reexecutada e mostra cinco registros de produto, inclusive o novo produto inativo com saldo zero e diferença zero.
- As sete capturas das consultas foram recebidas e conferidas; a captura 7 já mostra os cinco produtos. Ainda falta adicionar os arquivos de evidência ao repositório.
- Dump original MariaDB e cópia adaptada para MySQL preparados. Falta testar a restauração da cópia em MySQL apenas se esse teste for exigido pelo professor; a equipe não precisa instalar MySQL no Fedora para continuar o desenvolvimento.
- Os builds do back-end (`npm run build`) e do front-end (`npm run build`) foram executados pela equipe em 05/12/2026, sem erros reportados.
- A equipe informou que executou os fluxos principais do sistema (catálogo, movimentação/estoque, pedidos, vendas e notas) sem identificar falhas. Isso é uma validação manual dos fluxos informados, não substitui a execução integral de todos os casos do roteiro de regressão.
- Consolidar este documento, os diagramas, o dicionário, a normalização e as evidências no PDF final da disciplina.

## 9. Referências internas do projeto

- backend/src/database/schema.sql — definição do banco físico.
- backend/src/database/seed.sql — dados de demonstração.
- backend/src/database/consultas.sql — consultas DQL preparadas para a atividade.
- docs/entrega-bd/E2_ProtagonistasADS_BD.sql — arquivo consolidado DDL + DML + DQL exigido para a E2.
- docs/guia-exportacao-dump-dbeaver.md — procedimento de exportação do dump pelo DBeaver.
- docs/diagramas.md — diagramas e relações descritas no repositório.
- README.md — contexto do projeto, funcionalidades, tecnologias e instruções para execução.

---
**Documento de trabalho acadêmico — Banco de Dados I — PI-2 — FATEC Indaiatuba.**
