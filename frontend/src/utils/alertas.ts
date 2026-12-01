import { toast } from "react-toastify";

// SweetAlert2 é carregado somente quando algum alerta é solicitado.
export async function swalSucesso(mensagem: string) {
    const { default: Swal } = await import("sweetalert2");

    return Swal.fire({
        title: "Sucesso!",
        text: mensagem,
        icon: "success",
        confirmButtonText: "OK",
        confirmButtonColor: "#d97713",
    });
}

export async function swalErro(mensagem: string) {
    const { default: Swal } = await import("sweetalert2");

    return Swal.fire({
        title: "Erro!",
        text: mensagem,
        icon: "error",
        confirmButtonText: "OK",
        confirmButtonColor: "#d97713",
    });
}

export async function swalAviso(mensagem: string) {
    const { default: Swal } = await import("sweetalert2");

    return Swal.fire({
        title: "Atenção!",
        text: mensagem,
        icon: "warning",
        confirmButtonText: "OK",
        confirmButtonColor: "#d97713",
    });
}

// Os textos dos botões podem mudar (ex.: "Sim, cancelar pedido" / "Voltar")
export async function swalConfirmacao(
    mensagem: string,
    textoConfirmar = "Confirmar",
    textoVoltar = "Cancelar"
) {
    const { default: Swal } = await import("sweetalert2");

    return Swal.fire({
        title: "Confirmação",
        text: mensagem,
        icon: "question",
        showCancelButton: true,
        confirmButtonText: textoConfirmar,
        cancelButtonText: textoVoltar,
        confirmButtonColor: "#d97713",
        cancelButtonColor: "#6b7280",
    });
}

// Toastify
export function toastSucesso(mensagem: string) {
    toast.success(mensagem);
}

export function toastAviso(mensagem: string) {
    toast.warning(mensagem);
}