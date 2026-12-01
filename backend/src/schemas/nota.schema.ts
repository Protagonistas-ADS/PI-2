import { z } from "zod";

// Mesmos valores do ENUM da coluna nota.status no banco
export const STATUS_NOTA = ["emitida", "cancelada"] as const;
export type StatusNota = typeof STATUS_NOTA[number];

export const NATUREZA_PADRAO = "Venda de mercadoria";

// Só aceita endereço http:// ou https:// (bloqueia "javascript:..." e afins,
// que poderiam rodar código quando o admin clicasse no link)
function linkSeguro(texto: string) {
    if (texto === "/notas/nota-demonstrativa.pdf") {
    return true;
    }
    try {
        const endereco = new URL(texto);
        return endereco.protocol === "http:" || endereco.protocol === "https:";
    } catch {
        return false;
    }
}

// Corpo de PATCH /notas/:id/link (só administrador): atualizar o caminho local ou a URL do PDF
export const AtualizarLinkNotaSchema = z.object({
    link_pdf: z.string({ error: "Informe o caminho do PDF." })
        .trim()
        .min(1, "O PDF não pode ficar sem link.")
        .max(500, "O link deve ter no máximo 500 caracteres.")
        .refine(linkSeguro, "Informe um link válido ou o caminho do PDF demonstrativo.")
});
