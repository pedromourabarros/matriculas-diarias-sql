# Matrículas e receita por escola em PostgreSQL

Quanto cada escola faturou com cursos de dados e como evoluiu o número de matrículas? O [script SQL](solucao_questao1.sql) responde às duas perguntas com uma base fictícia de duas escolas, quatro cursos e oito estudantes.

## Como reproduzir

Use um banco PostgreSQL de testes vazio. O script cria as tabelas `schools`, `courses` e `students`, insere os exemplos e executa as duas consultas.

```bash
git clone https://github.com/pedromourabarros/matriculas-diarias-sql.git
cd matriculas-diarias-sql
createdb matriculas_demo
psql -v ON_ERROR_STOP=1 -d matriculas_demo -f solucao_questao1.sql
```

Se preferir, abra o arquivo no editor SQL conectado a uma base vazia. Para repetir o teste, use uma nova base, pois o script cria tabelas e chaves primárias.

## O que conferir

A primeira consulta relaciona alunos, cursos e escolas com `JOIN`. O filtro `ILIKE 'data%'` exclui a única matrícula em Python Programming. Restam **7 matrículas**, com receita total de **6.400** na unidade monetária da base.

| Escola | Data | Matrículas | Receita | Acumulado de matrículas |
| --- | --- | ---: | ---: | ---: |
| A | 01/01/2024 | 2 | 2.000 | 2 |
| A | 02/01/2024 | 1 | 800 | 3 |
| A | 03/01/2024 | 2 | 1.800 | 5 |
| B | 02/01/2024 | 1 | 900 | 1 |
| B | 04/01/2024 | 1 | 900 | 2 |

A tabela combina os resultados das duas consultas para facilitar a conferência. A segunda usa CTEs e funções de janela para calcular o acumulado e as médias móveis por escola. Em 03/01, a média da Escola A é **1,67** matrícula por data registrada.

### Como interpretar as janelas

As janelas de 7 e 30 linhas consideram datas com matrículas. A Escola B não tem registro em 03/01, por isso a média em 04/01 é 1,00. Para calcular médias por dia corrido, seria preciso incluir as datas sem movimento com valor zero antes de aplicar as funções de janela.
