# E1 — Grupo 5 | Banco de Dados I

## Execução

1. Utilize uma instância MariaDB de teste.
2. Abra o arquivo consolidado `E1_Grupo5_BD.sql`, incluído no pacote final `E1_Grupo5_Entrega_Final.zip`, no DBeaver e execute-o integralmente. O script consolidado completo é distribuído no pacote, não no diretório histórico E2 do repositório.
3. O script cria e seleciona PI2_E1_GRUPO5; ele não deve ser executado sobre o banco operacional PI2.
4. As sete consultas DQL também estão versionadas em [E1_Grupo5_Consultas.sql](E1_Grupo5_Consultas.sql).
5. Execute [E1_Grupo5_Verificar_Derivados.sql](E1_Grupo5_Verificar_Derivados.sql). O resultado esperado é zero registros.

## Campos derivados removidos

O schema acadêmico não armazena produto.quantidade_estoque, pedido_item.subtotal, nota_item.subtotal, venda.valor_total nem nota.valor_total. Subtotais e totais são calculados nas consultas; o saldo é obtido pelo histórico de entradas e saídas. preco_unitario foi mantido nos itens por preservar o preço histórico.

## Dados

O seed contém 8 usuários, 4 produtos, 15 pedidos, 19 itens de pedido, 6 vendas, 7 notas, 10 itens de nota e 24 movimentações de estoque. Os produtos ativos correspondem aos três modelos de paletes de madeira comercializados; o quarto registro é inativo e preserva histórico de demonstração.

## Tipos categóricos

No modelo lógico, perfil, status e tipo são VARCHAR, com tamanhos definidos no modelo. No DDL físico MariaDB, esses campos usam ENUM. Os valores aceitos estão descritos no dicionário de dados.

## Separação

PI2_E1_GRUPO5 é a cópia acadêmica normalizada. PI2 é o banco operacional da aplicação e permanece separado. Não confundir os dois schemas.

## Compatibilidade

A execução confirmada foi no MariaDB 12.3.4 no Fedora. A cópia de dump compatível com MySQL foi adaptada estaticamente, mas não foi restaurada em uma instância MySQL.
