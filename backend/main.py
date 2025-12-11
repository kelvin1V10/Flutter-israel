from fastapi import FastAPI, HTTPException
from sqlmodel import SQLModel, Field, create_engine, Session, select
from typing import List, Optional
from datetime import datetime, timedelta
import random

DB_FILE = "database.db" 
DB_URL = f"sqlite:///{DB_FILE}"
db_engine = create_engine(DB_URL, connect_args={"check_same_thread": False})
app = FastAPI()

# Modelo para o Ponto de Monitoramento (Nome alterado)
class MonitoramentoPonto(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    # Nomes internos alterados para variar a estrutura do modelo
    nomeLocal: str = Field(alias="localSensor") 
    tipoDispositivo: str = Field(alias="tipo")
    macDispositivo: Optional[str] = Field(default=None, alias="macAddress")
    coordenadaLat: float = Field(alias="latitude")
    coordenadaLong: float = Field(alias="longitude")
    contatoResponsavel: str = Field(alias="responsavel")
    detalhesExtras: Optional[str] = Field(default=None, alias="observacao")
    statusOperacional: int = Field(default=1, alias="status_operacional")

# Modelo de Filtro (Nome alterado)
class ParametrosLeitura(SQLModel):
    ponto_id: int = Field(alias="sensor_id") 
    inicio_data: Optional[str] = Field(default=None, alias="de")
    fim_data: Optional[str] = Field(default=None, alias="ate")

@app.on_event("startup")
def setup_db():
    SQLModel.metadata.create_all(db_engine)

@app.get("/pontos_monitoramento/", response_model=List[MonitoramentoPonto])
def obter_pontos():
    """Lista todos os pontos de monitoramento cadastrados."""
    with Session(db_engine) as sessao:
        pontos = sessao.exec(select(MonitoramentoPonto)).all()
        return pontos

@app.post("/pontos_monitoramento/", response_model=MonitoramentoPonto)
def registrar_ponto(ponto: MonitoramentoPonto):
    """Cadastra um novo ponto de monitoramento."""
    with Session(db_engine) as sessao:
        sessao.add(ponto)
        sessao.commit()
        sessao.refresh(ponto) 
        return ponto

@app.put("/pontos_monitoramento/{ponto_id}")
def modificar_ponto(ponto_id: int, dados_atualizados: MonitoramentoPonto):
    """Atualiza os dados de um ponto de monitoramento existente."""
    with Session(db_engine) as sessao:
        ponto_db = sessao.get(MonitoramentoPonto, ponto_id)
        
        if not ponto_db:
            raise HTTPException(status_code=404, detail="Ponto de Monitoramento não encontrado")
        
        dados_ponto = dados_atualizados.dict(exclude_unset=True)
        for chave, valor in dados_ponto.items():
            if chave != 'id': 
                setattr(ponto_db, chave, valor)
        
        sessao.add(ponto_db)
        sessao.commit()
        sessao.refresh(ponto_db)
        return {"mensagem": "Ponto de monitoramento atualizado!", "ponto": ponto_db}

@app.post("/leituras_historico/")
def simular_leituras(parametros: ParametrosLeitura):
    """Retorna dados simulados de leituras para o gráfico."""
    leituras_simuladas = []
    momento_atual = datetime.now()

    # Simula 20 pontos de dados nas últimas 10 horas
    for i in range(20):
        tempo = momento_atual - timedelta(minutes=i*30)
        valor_aleatorio = random.uniform(18.0, 32.0)
        
        leituras_simuladas.append({
            "sensor_id": parametros.ponto_id,
            "valor": round(valor_aleatorio, 2),
            "timestamp": tempo.isoformat()
        })
        
    return list(reversed(leituras_simuladas))