# Banco de Dados I — E1 | Grupo 5

> **Versão final da atividade: 07/12/2026.** Este documento descreve a cópia normalizada criada especificamente para a E1. Ela é independente do banco operacional utilizado pela aplicação do Projeto Integrador II.

## Identificação

| Campo | Informação |
|---|---|
| Instituição | FATEC Indaiatuba |
| Curso | Análise e Desenvolvimento de Sistemas |
| Disciplina | Banco de Dados I |
| Professor | Marlon Palata Fanger Rodrigues |
| Projeto | Projeto Integrador II (PI-2) |
| Grupo | Grupo 5 |
| Empresa real | S Ferraretto |
| Razão social | Ferraretto Comércio e Consultoria Empresarial LTDA |
| Localização | Salto — SP |

A empresa comercializa paletes de madeira. O banco acadêmico organiza usuários, produtos, pedidos e itens, vendas, notas demonstrativas e movimentações de estoque. As notas no padrão NF-DEMO são demonstrativas e não possuem validade fiscal.

## Escopo e modelo

O banco possui oito relações: usuario, produto, pedido, pedido_item, venda, nota, nota_item e movimentacao_estoque. Cliente e Administrador são especializações totais e disjuntas de Usuario no MER; os subtipos herdam id_usuario como PK/FK e não possuem atributos próprios. No modelo lógico, a especialização é representada por usuario.perfil VARCHAR(20); pedido.fk_cliente_id referencia usuario.id.

As relações N:N entre Pedido e Produto e entre Nota e Produto são resolvidas pelas tabelas associativas pedido_item e nota_item, com FKs para ambas as entidades participantes.

Os modelos oficiais da E1 foram editados no brModelo 3.2.0. Os arquivos .brM3 são as fontes nativas; os PDFs individuais são as respectivas visualizações. Mermaid e outras ferramentas de desenho não substituem os modelos exigidos pelo professor.

## Normalização

Os cinco atributos abaixo são identificados como derivados no MER e não existem no modelo lógico nem no DDL do schema acadêmico:

| Tabela | Atributo derivado |
|---|---|
| produto | quantidade_estoque |
| pedido_item | subtotal |
| venda | valor_total |
| nota | valor_total |
| nota_item | subtotal |

Subtotais e totais são calculados nas consultas a partir de quantidade * preco_unitario. O saldo do estoque é calculado por entradas menos saídas em movimentacao_estoque. preco_unitario permanece nos itens por preservar o preço histórico praticado.

No modelo lógico, os campos categóricos são VARCHAR: usuario.perfil VARCHAR(20), pedido.status VARCHAR(20), nota.status VARCHAR(20) e movimentacao_estoque.tipo VARCHAR(10). O DDL físico MariaDB utiliza ENUM para esses campos, como recurso específico do SGBD; os valores aceitos constam no dicionário da documentação final.

## Banco acadêmico separado da aplicação

- Banco acadêmico E1: PI2_E1_GRUPO5. É a cópia normalizada executada no DBeaver para a atividade.
- Banco operacional do PI-2: PI2. Permanece separado e inalterado para não comprometer os serviços e telas existentes, que ainda usam valores operacionais calculados.

**Não execute o script acadêmico sobre PI2.**

## Seed e validação registrada

| Tabela | Registros |
|---|---:|
| usuario | 8 |
| produto | 4 |
| pedido | 15 |
| pedido_item | 19 |
| venda | 6 |
| nota | 7 |
| nota_item | 10 |
| movimentacao_estoque | 24 |

A cópia PI2_E1_GRUPO5 foi executada no MariaDB do Fedora e conferida no DBeaver. As sete consultas DQL foram executadas. A consulta em information_schema para verificar os cinco campos derivados retornou zero registros.

As consultas cobrem: pedidos e clientes; itens de pedido com subtotal calculado; total de vendas por cliente; entradas, saídas e saldo por produto; notas demonstrativas com total pelos itens; produtos com preço acima da média; e saldo calculado somente pelo histórico de movimentações.

## Limitações

- A execução confirmada foi feita no MariaDB 12.3.4. O dump adaptado para MySQL foi inspecionado estaticamente, mas não foi restaurado em uma instância MySQL.
- O banco operacional PI2 não foi refatorado para retirar colunas calculáveis, pois a aplicação depende delas. A base normalizada acadêmica é PI2_E1_GRUPO5.
- As PDFs/DOCX e os arquivos binários finais dos modelos/evidências são distribuídos no pacote de entrega E1. Os modelos e capturas antigos ainda preservados em pastas históricas deste repositório não substituem os arquivos finais.

## Arquivos versionados no repositório

- [Orientações de execução da E1](entrega-bd/E1_Grupo5_LEIA-ME.md).
- [Sete consultas DQL](entrega-bd/E1_Grupo5_Consultas.sql).
- [Verificação da ausência dos atributos derivados](entrega-bd/E1_Grupo5_Verificar_Derivados.sql).
- [Distinção entre os artefatos E1 e E2](entrega-bd/README.md).
- Os arquivos binários finais (.brM3, PDFs e sete capturas DBeaver) acompanham o pacote final E1 entregue pelo grupo. As cópias anteriores que já estavam versionadas em `docs/referencias/modelos-brmodelo/` e `docs/prints/banco-de-dados/` estão identificadas como históricas nos respectivos README dessas pastas.
