#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Avisos e lembretes de WhatsApp do Controle de Demandas (IA-XTECH).

Roda no GitHub Actions a cada poucos minutos. Le as demandas e os telefones
no Firestore, e envia pelo Z-API:
  1) AVISO: quando a demanda foi salva com "Avisar no WhatsApp" marcado.
  2) LEMBRETE: cerca de 1 hora antes do horario de inicio (cada dia do periodo).

Variaveis de ambiente (GitHub Secrets):
  FIREBASE_SERVICE_ACCOUNT  JSON da conta de servico do Firebase
  ZAPI_INSTANCE, ZAPI_TOKEN, ZAPI_CLIENT_TOKEN   dados do Z-API
  MODO            normal | simulacao (nao envia, nao grava) | teste (envia 1 mensagem)
  TELEFONE_TESTE  usado no modo teste
"""
import json
import os
import re
import sys
import time
from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

TZ = ZoneInfo("America/Sao_Paulo")
ANTECEDENCIA_MIN = 60    # lembrete: 1 hora antes
MAX_ENVIOS = 30          # limite de mensagens por execucao (seguranca)
PAUSA_SEG = 4            # pausa entre mensagens (parece mais natural e protege o numero)
MAX_DIAS = 120


# ----------------------------- utilidades -----------------------------
def so_digitos(s):
    return re.sub(r"\D", "", str(s or ""))


def normaliza_fone(s):
    """Devolve 55 + DDD + numero, ou '' se o telefone nao parecer valido."""
    d = so_digitos(s)
    if d.startswith("55") and len(d) in (12, 13):
        return d
    if len(d) in (10, 11):
        return "55" + d
    return ""


def chave_nome(n):
    return re.sub(r"\s+", " ", str(n or "")).strip().upper()


def lista(s):
    return [x.strip() for x in str(s or "").split(",") if x.strip()]


def para_data(s):
    try:
        return datetime.strptime(str(s), "%Y-%m-%d").date()
    except ValueError:
        return None


def para_hora(s):
    try:
        return datetime.strptime(str(s), "%H:%M").time()
    except ValueError:
        return None


def fmt_data(d):
    return d.strftime("%d/%m/%Y")


def dias_do_periodo(d):
    ini = para_data(d.get("inicio")) or para_data(d.get("prazo"))
    fim = para_data(d.get("prazo")) or ini
    if not ini or not fim or fim < ini:
        return []
    out, cur = [], ini
    while cur <= fim and len(out) < MAX_DIAS:
        out.append(cur)
        cur += timedelta(days=1)
    return out


# ----------------------------- mensagens -----------------------------
def quando(d):
    dias = dias_do_periodo(d)
    hi, hf = d.get("hora_ini") or "", d.get("hora_fim") or ""
    horas = (hi + "–" + hf) if hi and hf else (hi or ("até " + hf if hf else ""))
    if not dias:
        return horas
    if len(dias) == 1:
        return fmt_data(dias[0]) + (" · " + horas if horas else "")
    return fmt_data(dias[0]) + " a " + fmt_data(dias[-1]) + (" · " + horas + " (todos os dias)" if horas else "")


def corpo(d):
    linhas = ["*" + (d.get("titulo") or "Demanda") + "*"]
    if d.get("cliente"):
        linhas.append("🏢 " + d["cliente"])
    if d.get("tipo"):
        linhas.append("🔖 " + d["tipo"])
    q = quando(d)
    if q:
        linhas.append("📅 " + q)
    if d.get("obs"):
        linhas.append("📝 " + str(d["obs"])[:300])
    return "\n".join(linhas)


def texto_aviso(d, nome):
    return "📋 *Nova demanda para você*, " + nome.title() + "\n\n" + corpo(d)


def texto_lembrete(d, nome, minutos):
    return ("⏰ *Lembrete* — começa em cerca de " + str(max(minutos, 1)) + " min\n\n" + corpo(d))


# ----------------------------- regra principal -----------------------------
def processar(demandas, fones, agora, enviar, max_envios=MAX_ENVIOS, pausa=0):
    """Decide o que enviar. Devolve (atualizacoes, relatorio).
    atualizacoes: {id_da_demanda: {campo: valor}}  | enviar(fone, texto) -> bool"""
    atualizacoes, rel, usados = {}, [], 0
    for d in demandas:
        if d.get("status") == "Concluído":
            continue
        nomes = lista(d.get("resp"))
        if not nomes:
            continue
        novo = {}

        # ---- 1) aviso de nova demanda ----
        if str(d.get("avisar")) == "1":
            feitos = lista(d.get("aviso_ok"))
            for n in nomes:
                if chave_nome(n) in [chave_nome(x) for x in feitos]:
                    continue
                fone = fones.get(chave_nome(n))
                if not fone:
                    rel.append("sem WhatsApp cadastrado: %s (demanda %s)" % (n, d.get("titulo")))
                    continue
                if usados >= max_envios:
                    rel.append("limite de envios atingido; o resto fica para a proxima execucao")
                    break
                ok = enviar(fone, texto_aviso(d, n))
                usados += 1
                if pausa:
                    time.sleep(pausa)
                rel.append("aviso %s -> %s: %s" % (d.get("titulo"), n, "ok" if ok else "FALHOU"))
                if ok:
                    feitos.append(n)
                    novo["aviso_ok"] = ",".join(feitos)

        # ---- 2) lembrete 1 hora antes ----
        hora = para_hora(d.get("hora_ini"))
        if hora:
            ok_dias = set(lista(d.get("dias_ok")))
            feitos = lista(d.get("lembretes_ok"))
            for dia in dias_do_periodo(d):
                if dia.isoformat() in ok_dias:
                    continue
                inicio = datetime.combine(dia, hora, tzinfo=TZ)
                if not (inicio - timedelta(minutes=ANTECEDENCIA_MIN) <= agora < inicio):
                    continue
                minutos = int((inicio - agora).total_seconds() // 60)
                for n in nomes:
                    chave = "%s@%s %s" % (chave_nome(n), dia.isoformat(), hora.strftime("%H:%M"))
                    if chave in feitos:
                        continue
                    fone = fones.get(chave_nome(n))
                    if not fone:
                        rel.append("sem WhatsApp cadastrado: %s (lembrete %s)" % (n, d.get("titulo")))
                        continue
                    if usados >= max_envios:
                        rel.append("limite de envios atingido; o resto fica para a proxima execucao")
                        break
                    ok = enviar(fone, texto_lembrete(d, n, minutos))
                    usados += 1
                    if pausa:
                        time.sleep(pausa)
                    rel.append("lembrete %s -> %s: %s" % (d.get("titulo"), n, "ok" if ok else "FALHOU"))
                    if ok:
                        feitos.append(chave)
                        novo["lembretes_ok"] = ",".join(feitos)
        if novo:
            atualizacoes[d["id"]] = novo
    return atualizacoes, rel


# ----------------------------- Z-API -----------------------------
def criar_enviador_zapi(instance, token, client_token):
    import requests
    url = "https://api.z-api.io/instances/%s/token/%s/send-text" % (instance, token)
    cab = {"Client-Token": client_token, "Content-Type": "application/json"}

    def enviar(fone, texto):
        try:
            r = requests.post(url, headers=cab, json={"phone": fone, "message": texto}, timeout=30)
            if r.status_code == 200:
                return True
            print("  Z-API respondeu %s: %s" % (r.status_code, r.text[:200]))
        except Exception as e:   # rede, timeout etc. (nao imprime a URL, que tem o token)
            print("  erro de rede ao enviar: %s" % type(e).__name__)
        return False
    return enviar


# ----------------------------- execucao -----------------------------
def main():
    modo = (os.environ.get("MODO") or "normal").strip().lower()
    simulacao = modo == "simulacao"

    def exige(nome):
        v = os.environ.get(nome, "").strip()
        if not v:
            sys.exit("Falta configurar o segredo %s no GitHub." % nome)
        return v

    if simulacao:
        def enviar(fone, texto):
            print("--- [SIMULACAO] enviaria para %s:\n%s\n" % (fone[:4] + "*****" + fone[-2:], texto))
            return True
    else:
        enviar = criar_enviador_zapi(exige("ZAPI_INSTANCE"), exige("ZAPI_TOKEN"), exige("ZAPI_CLIENT_TOKEN"))

    if modo == "teste":
        fone = normaliza_fone(os.environ.get("TELEFONE_TESTE"))
        if not fone:
            sys.exit("Informe um telefone valido (DDD + numero) para o teste.")
        ok = enviar(fone, "✅ Teste do Controle de Demandas IA-XTECH: o envio de WhatsApp está funcionando.")
        print("Mensagem de teste:", "enviada" if ok else "FALHOU")
        sys.exit(0 if ok else 1)

    import firebase_admin
    from firebase_admin import credentials, firestore
    cred = credentials.Certificate(json.loads(exige("FIREBASE_SERVICE_ACCOUNT")))
    firebase_admin.initialize_app(cred)
    db = firestore.client()

    fones = {}
    for doc in db.collection("equipe").stream():
        x = doc.to_dict() or {}
        f = normaliza_fone(x.get("telefone"))
        if x.get("nome") and f:
            fones[chave_nome(x["nome"])] = f
    demandas = []
    for doc in db.collection("demandas").stream():
        x = doc.to_dict() or {}
        x["id"] = doc.id
        demandas.append(x)

    agora = datetime.now(TZ)
    print("Agora (Brasilia): %s | demandas: %d | pessoas com WhatsApp: %d | modo: %s"
          % (agora.strftime("%d/%m/%Y %H:%M"), len(demandas), len(fones), modo))
    atualizacoes, rel = processar(demandas, fones, agora, enviar, pausa=0 if simulacao else PAUSA_SEG)
    for linha in rel:
        print(" -", linha)
    if not rel:
        print("Nada a enviar agora.")
    if not simulacao:
        for id_, campos in atualizacoes.items():
            db.collection("demandas").document(id_).update(campos)
    elif atualizacoes:
        print("(simulacao: nada foi gravado nem enviado de verdade)")


if __name__ == "__main__":
    main()
