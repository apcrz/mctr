# MCTR - Módulo de Controle de Títulos a Receber

Sistema de gestão de títulos financeiros, desenvolvido em **xHarbour / Harbour** **, com banco de dados em arquivos **DBF**.

---

## Funcionalidades
- Cadastro de sacados
- Inclusão de novos títulos a receber
- Consulta e listagem de títulos
- Baixa / Quitação de títulos (total ou parcial)
- Cálculo automático de juros e multa por atraso
- Relatório de inadimpleência com exportação para arquivo TXT
- Criação automática das estruturas de tabelas na primeira execução
- Aplicação automática de mudanças nas estruturas das tabelas
- Geração de dados fictícios para testes

---

## Regras de Negócio - Atualização Monetária

**Fórmula de cálculo:**

```harbour
Valor Corrigido = VALOR_ORIG * (1 + MULTA_PERC/100) + 
                  VALOR_ORIG * (JUROS_PERC/100/30 * dias_atraso)

Multa: aplicada uma única vez sobre o valor original
Juros: calculados diariamente (taxa mensal ÷ 30)
```

## Estrutura do Projeto

```
MCTR/
├── MCTR.hbp              # Arquivo de build
├── run.sh                # Script de compilação e execução
├── src/                  # Fontes
│   ├── mctr.prg
│   ├── dbfutils.prg
│   ├── utils.prg
│   ├── sacados.prg
│   ├── incluir_titulos.prg
│   ├── consultar_titulos.prg
│   ├── baixar_titulo.prg
│   ├── relatorio.prg
│   └── seed.prg
├── TITULOS.DBF / .CDX / .FPT
├── SACADOS.DBF / .CDX
└── README.md
```


## Como Executar

```bash
./run.sh
```

ou manualmente
```bash
hbmk2 MCTR.hbp
./MCTR
```

## Principais Arquivos

| Arquivo            | Responsabilidade                    |
| ------------------ | ----------------------------------- |
| mctr.prg           | Menu principal                      |
| dbfutils.prg       | Criação e validação das tabelas DBF |
| relatorio.prg      | Relatório de inadimplência e TXT    |
| baixar_titulo.prg  | Processo de baixa                   |
| incluir_titulo.prg | Inclusão de títulos                 |
| sacados.prg        | Cadastro de Sacados                 |
| seed.prg           | Geração de dados para testes        |

## Observações
- Sistema 100% console
- Utiliza RDD DBFCDX
- Arquivos DBF são criados automaticamente
- Relatório de inadimplência gera o arquivo `inadimplencia.txt` na raiz

**Desenvolvido por allan Possani da Cruz**
**Junho/2026**