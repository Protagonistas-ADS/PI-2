// Formata IDs internos como códigos de seis algarismos.
export function formatarCodigo(id: number): string {
    return String(id).padStart(6, "0");
}

// Permite pesquisar tanto pelo código completo quanto pelo ID original.
export function correspondeCodigo(id: number, termo: string): boolean {
    const codigo = formatarCodigo(id);
    const termoSemZeros = termo.replace(/^0+(?=\d)/, "");

    return termo === codigo || termoSemZeros === String(id);
}