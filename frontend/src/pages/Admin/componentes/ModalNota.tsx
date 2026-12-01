import { useEffect, useState, type FormEvent } from "react";
import { FiX } from "react-icons/fi";

import ModalBase from "../../../components/Modais/ModalBase";

import { atualizarLinkNota } from "../../../services/notaApi";
import type { NotaFiscal } from "../../../types/nota";

import { obterMensagemErro } from "../../../utils/obterMensagemErro";
import { toastSucesso } from "../../../utils/alertas";

import { FormularioAdmin, CabecalhoJanela } from "../style";

interface ModalNotaProps {
    nota: NotaFiscal;
    aoFechar: () => void;
    aoSalvar: () => void;
}

function erroLink(link: string) {
    const texto = link.trim();

    if (!texto) {
        return "Informe o caminho do PDF.";
    }

    if (texto === "/notas/nota-demonstrativa.pdf") {
        return "";
    }

    try {
        const endereco = new URL(texto);

        if (endereco.protocol === "http:" || endereco.protocol === "https:") {
            return "";
        }
    } catch {
        // Mostra o aviso abaixo.
    }

    return "Informe um link HTTP/HTTPS válido ou o caminho do PDF demonstrativo.";
}

function ModalNota({ nota, aoFechar, aoSalvar }: ModalNotaProps) {
    const [link, setLink] = useState(nota.link_pdf ?? "");
    const [tentouEnviar, setTentouEnviar] = useState(false);
    const [salvando, setSalvando] = useState(false);
    const [erroServidor, setErroServidor] = useState("");

    useEffect(() => {
        function aoTeclar(evento: KeyboardEvent) {
            if (evento.key === "Escape" && !salvando) aoFechar();
        }

        window.addEventListener("keydown", aoTeclar);
        return () => window.removeEventListener("keydown", aoTeclar);
    }, [aoFechar, salvando]);

    const avisoLink = tentouEnviar ? erroLink(link) : "";

    async function enviar(evento: FormEvent) {
        evento.preventDefault();
        setTentouEnviar(true);
        setErroServidor("");

        if (erroLink(link)) return;

        setSalvando(true);

        try {
            await atualizarLinkNota(nota.id, link.trim());
            toastSucesso("Link da nota " + nota.numero + " salvo.");
            aoSalvar();
            aoFechar();
        } catch (error) {
            setErroServidor(obterMensagemErro(error, "Não foi possível atualizar o link do PDF."));
        } finally {
            setSalvando(false);
        }
    }

    return (
        <ModalBase aoFechar={() => { if (!salvando) aoFechar(); }} larguraMaxima={560}>
            <CabecalhoJanela>
                <div>
                    <h2 id="titulo-janela-nota">Link da nota {nota.numero}</h2>
                    <p>Informe o caminho do PDF demonstrativo ou uma URL HTTP/HTTPS válida.</p>
                </div>
                <button type="button" onClick={aoFechar} disabled={salvando} aria-label="Fechar">
                    <FiX />
                </button>
            </CabecalhoJanela>

            <FormularioAdmin onSubmit={enviar} noValidate aria-labelledby="titulo-janela-nota">
                <label>
                    <span>Caminho do PDF demonstrativo ou URL</span>
                    <input
                        type="text"
                        value={link}
                        onChange={(evento) => setLink(evento.target.value)}
                        placeholder="/notas/nota-demonstrativa.pdf"
                        maxLength={500}
                        autoFocus
                        aria-invalid={avisoLink ? true : undefined}
                    />
                    {avisoLink && <span className="erro">{avisoLink}</span>}
                </label>

                {erroServidor && <p className="erro" role="alert">{erroServidor}</p>}

                <div className="acoes-formulario">
                    <button type="button" className="botao-voltar" onClick={aoFechar} disabled={salvando}>
                        Voltar
                    </button>
                    <button type="submit" className="botao-principal" disabled={salvando}>
                        {salvando ? "Salvando..." : "Salvar link"}
                    </button>
                </div>
            </FormularioAdmin>
        </ModalBase>
    );
}

export default ModalNota;
