"""
EatUP — Servidor WebSocket (versão completa)
============================================
Agora o desktop também envia eventos de item ao servidor,
igual ao garçom. Tudo passa pelo servidor.

Instale: pip install websockets
Execute: python servidor_ws.py
"""


import os
import asyncio
import json
import logging
import socket
from datetime import datetime

import websockets
from websockets.server import WebSocketServerProtocol

ARQUIVO_CARDAPIO = r"C:\Users\DAVI\Documents\cardapio.json"


HOST = "0.0.0.0"
PORT = 8765

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    datefmt="%H:%M:%S",
)
log = logging.getLogger("eatup-ws")

# ── ESTADO CENTRAL ────────────────────────────────────────────────────────────

clientes: dict[WebSocketServerProtocol, dict] = {}

estado_mesas: dict[int, dict] = {
    i: {"aberta": False, "garcom": None, "itens": [], "total": 0.0}
    for i in range(1, 21)
}

catalogo: list[dict] = []

# ── HELPERS ───────────────────────────────────────────────────────────────────

def msg(tipo: str, **dados) -> str:
    return json.dumps({"tipo": tipo, "ts": datetime.now().isoformat(), **dados})

def recalcular_total(mesa: dict) -> float:
    return sum(it["preco"] * it["quantidade"] for it in mesa["itens"])

async def broadcast(payload: str, excluir: WebSocketServerProtocol | None = None):
    alvos = [ws for ws in clientes if ws != excluir]
    if alvos:
        await asyncio.gather(
            *[ws.send(payload) for ws in alvos],
            return_exceptions=True,
        )

async def broadcast_estado_completo():
    payload = msg(
        "estado_completo",
        mesas=estado_mesas,
        catalogo=catalogo,
        quantidade_mesas=len(estado_mesas),
    )
    await broadcast(payload)
    log.info(f"  [broadcast] estado_completo → {len(clientes)} clientes")

async def broadcast_mesa(numero: int):
    """Broadcast apenas da mesa alterada — mais eficiente."""
    payload = msg("mesa_atualizada", mesa=numero, dados=estado_mesas[numero])
    await broadcast(payload)
    log.info(f"  [broadcast] mesa_atualizada mesa={numero} → {len(clientes)} clientes")

# ── LÓGICA COMPARTILHADA DE ITEM ──────────────────────────────────────────────

async def _processar_adicionar_item(
    ws: WebSocketServerProtocol,
    numero_mesa: int,
    produto_id: str,
    garcom_nome: str,
) -> bool:
    """
    Lógica comum usada tanto pelo garçom (pedido_novo)
    quanto pelo desktop (item_adicionado).
    Retorna True se processou com sucesso.
    """
    if numero_mesa not in estado_mesas:
        await ws.send(msg("erro", detalhe=f"Mesa {numero_mesa} não existe"))
        return False

    produto = next((p for p in catalogo if p["id"] == produto_id), None)
    if not produto:
        await ws.send(msg("erro", detalhe=f"Produto {produto_id} não encontrado"))
        return False

    mesa = estado_mesas[numero_mesa]
    mesa["aberta"] = True
    if garcom_nome:
        mesa["garcom"] = garcom_nome

    item_existente = next(
        (it for it in mesa["itens"] if it["produto_id"] == produto_id), None
    )
    if item_existente:
        item_existente["quantidade"] += 1
    else:
        mesa["itens"].append({
            "produto_id": produto_id,
            "nome":       produto["nome"],
            "preco":      produto["preco"],
            "quantidade": 1,
        })

    mesa["total"] = recalcular_total(mesa)
    log.info(f"  Item: Mesa {numero_mesa} | {produto['nome']} | {garcom_nome or 'caixa'}")
    return True


async def _processar_alterar_quantidade(
    ws: WebSocketServerProtocol,
    numero_mesa: int,
    produto_id: str,
    delta: int,
) -> bool:
    """
    Incrementa ou decrementa quantidade de um item.
    Remove o item se chegar a zero.
    """
    if numero_mesa not in estado_mesas:
        await ws.send(msg("erro", detalhe=f"Mesa {numero_mesa} não existe"))
        return False

    mesa = estado_mesas[numero_mesa]
    item = next((it for it in mesa["itens"] if it["produto_id"] == produto_id), None)

    if not item:
        await ws.send(msg("erro", detalhe=f"Item {produto_id} não está na mesa {numero_mesa}"))
        return False

    item["quantidade"] += delta
    if item["quantidade"] <= 0:
        mesa["itens"].remove(item)

    if not mesa["itens"]:
        mesa["aberta"] = False

    mesa["total"] = recalcular_total(mesa)
    log.info(f"  Qtd: Mesa {numero_mesa} | produto={produto_id} | delta={delta:+d}")
    return True

# ── HANDLERS ──────────────────────────────────────────────────────────────────

async def handle_identificar(ws: WebSocketServerProtocol, dados: dict):
    clientes[ws] = {
        "tipo": dados.get("tipo_cliente", "garcom"),
        "nome": dados.get("nome", "Anônimo"),
    }
    log.info(f"  [{clientes[ws]['tipo'].upper()}] {clientes[ws]['nome']}")
    # Envia estado atual apenas para o novo cliente
    await ws.send(msg(
        "estado_completo",
        mesas=estado_mesas,
        catalogo=catalogo,
        quantidade_mesas=len(estado_mesas),
    ))


async def handle_pedido_novo(ws: WebSocketServerProtocol, dados: dict):
    """Garçom adiciona item via celular."""
    ok = await _processar_adicionar_item(
        ws,
        numero_mesa=dados.get("mesa"),
        produto_id=dados.get("produto_id"),
        garcom_nome=dados.get("garcom", clientes.get(ws, {}).get("nome", "")),
    )
    if ok:
        await broadcast_mesa(dados["mesa"])


async def handle_item_adicionado(ws: WebSocketServerProtocol, dados: dict):
    """
    Desktop adiciona item via caixa.
    Mesmo fluxo do garçom — o servidor processa e faz broadcast.
    """
    ok = await _processar_adicionar_item(
        ws,
        numero_mesa=dados.get("mesa"),
        produto_id=dados.get("produto_id"),
        garcom_nome=dados.get("garcom", ""),
    )
    if ok:
        await broadcast_mesa(dados["mesa"])


async def handle_item_alterado(ws: WebSocketServerProtocol, dados: dict):
    """
    Desktop alterou quantidade de um item (+1 ou -1).
    Broadcast para todos verem a mudança.
    """
    ok = await _processar_alterar_quantidade(
        ws,
        numero_mesa=dados.get("mesa"),
        produto_id=dados.get("produto_id"),
        delta=dados.get("delta", 0),
    )
    if ok:
        await broadcast_mesa(dados["mesa"])


async def handle_mesa_liberar(ws: WebSocketServerProtocol, dados: dict):
    numero_mesa = dados.get("mesa")
    if numero_mesa not in estado_mesas:
        return
    estado_mesas[numero_mesa] = {
        "aberta": False, "garcom": None, "itens": [], "total": 0.0,
    }
    log.info(f"  Mesa {numero_mesa} liberada")
    await broadcast_mesa(numero_mesa)


async def handle_catalogo_atualizar(ws: WebSocketServerProtocol, dados: dict):
    global catalogo
    novo = dados.get("catalogo")
    if not isinstance(novo, list):
        return
    catalogo = novo
    log.info(f"  Catálogo: {len(catalogo)} produtos")
    await broadcast_estado_completo()


async def handle_quantidade_mesas(ws: WebSocketServerProtocol, dados: dict):
    global estado_mesas
    nova_qtd = max(1, min(100, int(dados.get("quantidade", 20))))
    atual = len(estado_mesas)

    if nova_qtd > atual:
        for i in range(atual + 1, nova_qtd + 1):
            estado_mesas[i] = {"aberta": False, "garcom": None, "itens": [], "total": 0.0}
    elif nova_qtd < atual:
        for i in range(nova_qtd + 1, atual + 1):
            estado_mesas.pop(i, None)

    log.info(f"  Mesas: {atual} → {nova_qtd}")
    await broadcast_estado_completo()


HANDLERS = {
    "identificar":        handle_identificar,
    "pedido_novo":        handle_pedido_novo,       # garçom
    "item_adicionado":    handle_item_adicionado,   # desktop ← NOVO
    "item_alterado":      handle_item_alterado,     # desktop ← NOVO
    "mesa_liberar":       handle_mesa_liberar,
    "catalogo_atualizar": handle_catalogo_atualizar,
    "quantidade_mesas":   handle_quantidade_mesas,
}

def carregar_cardapio():
    global catalogo

    try:
        ...
        return True

    except Exception as e:
        log.error(f"Erro ao carregar cardápio: {e}")
        return False


async def monitorar_cardapio():
    ultima_modificacao = 0

    while True:
        try:
            atual = os.path.getmtime(ARQUIVO_CARDAPIO)

            if atual != ultima_modificacao:
                ultima_modificacao = atual

                log.info("Cardápio alterado")

                if carregar_cardapio():
                    await broadcast_estado_completo()

        except Exception as e:
            log.error(f"Monitoramento: {e}")

        await asyncio.sleep(1)

# ── LOOP PRINCIPAL ────────────────────────────────────────────────────────────

async def handler(ws: WebSocketServerProtocol):
    clientes[ws] = {"tipo": "desconhecido", "nome": "?"}
    ip = ws.remote_address[0]
    log.info(f"Conexão: {ip}")
    try:
        async for raw in ws:
            try:
                dados = json.loads(raw)
                tipo  = dados.get("tipo", "")
                fn    = HANDLERS.get(tipo)
                if fn:
                    await fn(ws, dados)
                else:
                    log.warning(f"Tipo desconhecido: {tipo}")
            except json.JSONDecodeError:
                log.error(f"JSON inválido de {ip}")
    except websockets.exceptions.ConnectionClosedOK:
        pass
    except websockets.exceptions.ConnectionClosedError as e:
        log.warning(f"Conexão encerrada com erro: {e}")
    finally:
        info = clientes.pop(ws, {})
        log.info(f"Desconectado: {info.get('nome', ip)}")


async def main():
    ip_local = socket.gethostbyname(socket.gethostname())

    log.info(f"EatUP WS Server → ws://{ip_local}:{PORT}")
    log.info("Aguardando conexões...")

    carregar_cardapio()

    async with websockets.serve(handler, HOST, PORT):

        asyncio.create_task(
            monitorar_cardapio()
        )

        await asyncio.Future()

if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        log.info("Servidor encerrado.")