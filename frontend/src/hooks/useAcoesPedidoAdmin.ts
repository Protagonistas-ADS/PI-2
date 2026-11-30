import { useState } from "react";

import { listarItensPedidoAdmin, alterarStatusPedido } from "../services/pedidoApi";
import type { PedidoComCliente, NovoStatusPedido, ItemJanela } from "../types/pedido";
import { MENSAGEM_SUCESSO } from "../utils/pedidoAdmin";
import { paraItensJanela } from "../utils/pedido";
import { obterMensagemErro } from "../utils/obterMensagemErro";
import { swalConfirmacao, swalErro, toastSucesso } from "../utils/alertas";
import { formatarCodigo } from "../utils/codigos";

// Ações do administrador sobre um pedido (mudar status e ver itens).
// Usado no Dashboard e na tabela de Pedidos, para as duas telas agirem igual.
// `recarregar` é chamado depois de cada mudança (os números e a lista mudam).
export function useAcoesPedidoAdmin(recarregar: () => Promise<void>) {
    const [pedidoOcupado, setPedidoOcupado] = useState<number | null>(null);
    const [pedidoAberto, setPedidoAberto] = useState<{ id: number; itens: ItemJanela[] } | null>(null);

    async function mudarStatus(pedido: PedidoComCliente, novoStatus: NovoStatusPedido) {
        // Cancelar e entregar pedem confirmação (entregar gera a venda e não volta)
        if (novoStatus === "cancelado") {
            const devolveEstoque = pedido.status !== "pendente";
            const resposta = await swalConfirmacao(
                `Cancelar o pedido ${formatarCodigo(pedido.id)} de ${pedido.cliente_nome}?` +
                (devolveEstoque ? " Os produtos voltam para o estoque." : "") +
                " Isso não pode ser desfeito.",
                "Sim, cancelar pedido",
                "Voltar"
            );
            if (!resposta.isConfirmed) return;
        }

        if (novoStatus === "entregue") {
            const resposta = await swalConfirmacao(
                `Confirmar que o pedido ${formatarCodigo(pedido.id)} foi retirado por ${pedido.cliente_nome}? ` +
                "A venda será registrada e o pedido não poderá mais ser alterado.",
                "Sim, foi entregue",
                "Voltar"
            );
            if (!resposta.isConfirmed) return;
        }

        setPedidoOcupado(pedido.id);

        try {
            await alterarStatusPedido(pedido.id, novoStatus);
            toastSucesso(`Pedido ${formatarCodigo(pedido.id)} ${MENSAGEM_SUCESSO[novoStatus]}.`);
        } catch (error) {
            swalErro(obterMensagemErro(error, "Não foi possível alterar o status do pedido."));
        } finally {
            // Recarrega sempre: os números e a lista mudam (e outro admin pode ter mexido)
            await recarregar();
            setPedidoOcupado(null);
        }
    }

    async function abrirItens(id: number) {
        try {
            const produtos = await listarItensPedidoAdmin(id);

            const itens = paraItensJanela(produtos);

            setPedidoAberto({ id, itens });
        } catch (error) {
            swalErro(obterMensagemErro(error, "Não foi possível abrir os itens do pedido."));
        }
    }

    return {
        pedidoOcupado,
        mudarStatus,
        pedidoAberto,
        abrirItens,
        fecharItens: () => setPedidoAberto(null)
    };
}
