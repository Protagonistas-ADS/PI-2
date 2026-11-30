import { lazy, Suspense, type ReactNode } from "react";
import { Routes, Route } from "react-router-dom";

// Páginas carregadas sob demanda
const TelaInicial = lazy(() => import("../pages/Compartilhadas/TelaInicial"));
const Catalogo = lazy(() => import("../pages/Cliente/Catalogo"));
const Cadastro = lazy(() => import("../pages/Compartilhadas/Cadastro"));
const Login = lazy(() => import("../pages/Compartilhadas/Login"));
const Perfil = lazy(() => import("../pages/Cliente/Perfil"));
const MeusPedidos = lazy(() => import("../pages/Cliente/MeusPedidos"));
const Carrinho = lazy(() => import("../pages/Cliente/Carrinho"));
const NaoEncontrada = lazy(() => import("../pages/Compartilhadas/NaoEncontrada"));

// Páginas administrativas
const Dashboard = lazy(() => import("../pages/Admin/Dashboard"));
const PerfilAdmin = lazy(() => import("../pages/Admin/Perfil"));
const PedidosAdmin = lazy(() => import("../pages/Admin/Pedidos"));
const UsuariosAdmin = lazy(() => import("../pages/Admin/Usuarios"));
const MovimentacoesAdmin = lazy(() => import("../pages/Admin/Movimentacoes"));
const VendasAdmin = lazy(() => import("../pages/Admin/Vendas"));
const NotasAdmin = lazy(() => import("../pages/Admin/Notas"));
const NaoEncontradaAdmin = lazy(() => import("../pages/Admin/NaoEncontrada"));

// Layout carregado somente ao entrar na área administrativa
const LayoutAdmin = lazy(() => import("../components/LayoutAdmin"));

// Componentes de proteção das rotas
import RotaProtegida from "../components/RotaProtegida";
import RotaPublica from "../components/RotaPublica";

// Exibe um estado de carregamento enquanto a página é baixada
function CarregandoPagina() {
    return (
        <div
            role="status"
            aria-live="polite"
            style={{
                minHeight: "45vh",
                display: "flex",
                alignItems: "center",
                justifyContent: "center",
                padding: "24px",
            }}
        >
            Carregando página...
        </div>
    );
}

// Mantém o carregamento isolado em cada rota
function PaginaSobDemanda({ children }: { children: ReactNode }) {
    return (
        <Suspense fallback={<CarregandoPagina />}>
            {children}
        </Suspense>
    );
}

function Rotas() {
    return (
        <Routes>
            <Route
                path="/"
                element={
                    <PaginaSobDemanda>
                        <RotaPublica>
                            <TelaInicial />
                        </RotaPublica>
                    </PaginaSobDemanda>
                }
            />

            <Route
                path="/cadastro"
                element={
                    <PaginaSobDemanda>
                        <RotaPublica>
                            <Cadastro />
                        </RotaPublica>
                    </PaginaSobDemanda>
                }
            />

            <Route
                path="/login"
                element={
                    <PaginaSobDemanda>
                        <RotaPublica>
                            <Login />
                        </RotaPublica>
                    </PaginaSobDemanda>
                }
            />

            {/* Catálogo é público: o visitante vê os produtos sem login */}
            <Route
                path="/catalogo"
                element={
                    <PaginaSobDemanda>
                        <Catalogo />
                    </PaginaSobDemanda>
                }
            />

            {/* Carrinho também é público; o login é pedido só para enviar o pedido */}
            <Route
                path="/carrinho"
                element={
                    <PaginaSobDemanda>
                        <Carrinho />
                    </PaginaSobDemanda>
                }
            />

            {/* Telas do cliente */}
            <Route
                path="/perfil"
                element={
                    <PaginaSobDemanda>
                        <RotaProtegida perfil="cliente">
                            <Perfil />
                        </RotaProtegida>
                    </PaginaSobDemanda>
                }
            />

            <Route
                path="/clientePedidos"
                element={
                    <PaginaSobDemanda>
                        <RotaProtegida perfil="cliente">
                            <MeusPedidos />
                        </RotaProtegida>
                    </PaginaSobDemanda>
                }
            />

            {/* Painel do administrador */}
            <Route
                path="/admin"
                element={
                    <PaginaSobDemanda>
                        <RotaProtegida perfil="administrador">
                            <LayoutAdmin />
                        </RotaProtegida>
                    </PaginaSobDemanda>
                }
            >
                <Route
                    index
                    element={
                        <PaginaSobDemanda>
                            <Dashboard />
                        </PaginaSobDemanda>
                    }
                />

                <Route
                    path="perfil"
                    element={
                        <PaginaSobDemanda>
                            <PerfilAdmin />
                        </PaginaSobDemanda>
                    }
                />

                <Route
                    path="pedidos"
                    element={
                        <PaginaSobDemanda>
                            <PedidosAdmin />
                        </PaginaSobDemanda>
                    }
                />

                <Route
                    path="usuarios"
                    element={
                        <PaginaSobDemanda>
                            <UsuariosAdmin />
                        </PaginaSobDemanda>
                    }
                />

                <Route
                    path="movimentacoes"
                    element={
                        <PaginaSobDemanda>
                            <MovimentacoesAdmin />
                        </PaginaSobDemanda>
                    }
                />

                <Route
                    path="vendas"
                    element={
                        <PaginaSobDemanda>
                            <VendasAdmin />
                        </PaginaSobDemanda>
                    }
                />

                <Route
                    path="notas"
                    element={
                        <PaginaSobDemanda>
                            <NotasAdmin />
                        </PaginaSobDemanda>
                    }
                />

                <Route
                    path="*"
                    element={
                        <PaginaSobDemanda>
                            <NaoEncontradaAdmin />
                        </PaginaSobDemanda>
                    }
                />
            </Route>

            {/* Qualquer outro endereço: página 404 do site */}
            <Route
                path="*"
                element={
                    <PaginaSobDemanda>
                        <NaoEncontrada />
                    </PaginaSobDemanda>
                }
            />
        </Routes>
    );
}

export default Rotas;