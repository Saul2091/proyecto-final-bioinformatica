# From FASTQ to GWAS: *Saccharomyces cerevisiae*

Proyecto académico de tres días basado en datos genómicos y fenotípicos del proyecto 1002 Yeast Genomes. Este repositorio contiene una plantilla funcional de pipeline Nextflow DSL2 y documentación. **No contiene resultados experimentales precalculados**: las cifras, figuras e interpretaciones deben completarse después de ejecutar el flujo con los datos reales.

## Objetivos
1. Control de calidad de FASTQ.
2. Alineamiento contra una referencia de *S. cerevisiae* que incluya los 16 cromosomas nucleares.
3. Llamado, filtrado y anotación de variantes.
4. Integración genotipo-fenotipo.
5. PCA y GWAS exploratorio.
6. Visualización e interpretación reproducible.

## Estructura
```text
.
├── main.nf
├── nextflow.config
├── samplesheet.csv
├── phenotypes.tsv
├── modules/
│   ├── fastp.nf
│   ├── align.nf
│   ├── variants.nf
│   ├── annotate.nf
│   └── association.nf
├── bin/plot_results.py
├── data/{fastq,reference,gwas}/
└── results/figures/
```

## Requisitos
Linux/macOS/WSL2, Java 17+, Nextflow, Docker (recomendado). Los contenedores de los procesos incluyen fastp, BWA/SAMtools, BCFtools, SnpEff y PLINK2. Verifique las versiones disponibles en su entorno antes de la ejecución.

## Datos de entrada

### FASTQ
Coloque lecturas pareadas en `data/fastq/` y complete `samplesheet.csv`:
```csv
sample,fastq_1,fastq_2
strain01,data/fastq/strain01_R1.fastq.gz,data/fastq/strain01_R2.fastq.gz
strain02,data/fastq/strain02_R1.fastq.gz,data/fastq/strain02_R2.fastq.gz
```
IDs únicos, sin espacios; las rutas deben existir.

### Referencia
Descargue una referencia FASTA de *S. cerevisiae* desde NCBI RefSeq o SGD, con los 16 cromosomas nucleares. Registre ensamblaje, versión, URL, fecha y SHA256. Colóquela en `data/reference/saccharomyces_cerevisiae.fa`.

### Fenotipos
`phenotypes.tsv` debe contener una columna `sample` y un fenotipo numérico. Los valores deben corresponder a las mismas cepas y condición experimental de los genotipos. La plantilla no incluye fenotipos reales.

### Genotipos para GWAS
El VCF generado con unas pocas muestras FASTQ demuestra el procesamiento de variantes, pero no es una cohorte adecuada para GWAS. Para el análisis poblacional utilice la matriz de genotipos publicada por 1002 Yeast Genomes, conviértala a PLINK2 (`.pgen/.pvar/.psam`) y documente fuente, versión, filtros, número de cepas y variantes. El prefijo de entrada `--gwas_prefix data/gwas/yeast` espera `yeast.pgen`, `yeast.pvar` y `yeast.psam`. El archivo de fenotipos debe estar en formato compatible con PLINK2, con IDs que coincidan con `.psam`.

## Ejecución
```bash
nextflow run main.nf -profile docker \
  --samplesheet samplesheet.csv \
  --reference data/reference/saccharomyces_cerevisiae.fa \
  --outdir results
```
Para activar PCA/GWAS:
```bash
nextflow run main.nf -profile docker \
  --samplesheet samplesheet.csv \
  --reference data/reference/saccharomyces_cerevisiae.fa \
  --phenotypes phenotypes.tsv \
  --gwas_prefix data/gwas/yeast \
  --outdir results
```
Reanudar tareas completadas:
```bash
nextflow run main.nf -profile docker -resume --samplesheet samplesheet.csv --reference data/reference/saccharomyces_cerevisiae.fa
```
Si no se proporciona `--gwas_prefix`, el pipeline omite PCA/GWAS. El módulo de asociación asume un fenotipo llamado `trait`; ajuste `--pheno-name` si el nombre real difiere.

## DAG conceptual

```mermaid
flowchart TD
 A[FASTQ pareados] --> B[fastp QC]
 B --> C[BWA MEM]
 R[Referencia FASTA] --> C
 C --> D[SAMtools sort/index]
 D --> E[BCFtools mpileup/call]
 E --> F[Filtrado VCF]
 F --> G[SnpEff anotación]
 G --> H[VCF anotado]
```

```mermaid
flowchart TD
 G[Genotipos poblacionales 1002] --> Q[PLINK2 QC]
 Q --> P[PCA]
 Q --> W[GWAS]
 F[Fenotipos emparejados] --> W
 P --> V[Figuras]
 W --> V
```

## Salidas
- `results/fastp/`: reportes HTML/JSON y FASTQ recortados.
- `results/alignment/`: BAM ordenados e indexados.
- `results/variants/`: VCF filtrados.
- `results/annotation/`: VCF anotados.
- `results/association/`: PCA y asociación.
- `results/figures/`: figuras generadas por el script Python.

## Figuras
Después de PCA y GWAS:
```bash
python bin/plot_results.py results/association/yeast_pca.eigenvec results/association/yeast_gwas.trait.glm.linear
```
El nombre del archivo GWAS puede variar según PLINK2 y el nombre del fenotipo.

## Interpretación (completar con resultados reales)
- FASTQ procesados: [n]
- Retención media de lecturas tras fastp: [%]
- Alineamiento por muestra: [%]
- Variantes antes/después del filtrado: [n]
- Variantes anotadas por impacto: [conteos]
- Cepas y variantes en PCA/GWAS: [n]
- Varianza explicada por PC1 y PC2: [%]
- Fenotipo y número de observaciones: [descripción/n]
- Asociaciones principales, p-valores y umbral: [resultados]

No confunda asociación con causalidad. Discuta estructura poblacional, parentesco, datos faltantes, tamaño de muestra y corrección por pruebas múltiples. El GWAS de este ejercicio es exploratorio.

## Plan de tres días
**Día 1:** preparar referencia y muestras; validar metadatos; ejecutar fastp y alineamiento; revisar QC y DAG.

**Día 2:** llamado, filtrado y anotación de variantes; validar VCF y conteos; preparar y validar matriz poblacional y fenotipos.

**Día 3:** ejecutar PCA y GWAS; generar figuras; completar interpretación; documentar y publicar en GitHub.

## Entrega
Repositorio GitHub con código del pipeline y README con descripción, instrucciones de ejecución, DAGs, figuras e interpretación breve. No se requiere reporte científico separado.

## Limitaciones
El llamado sobre pocas muestras es demostrativo y no sustituye la matriz poblacional para GWAS. El GWAS requiere genotipos y fenotipos emparejados. El modelo lineal básico es exploratorio y no corrige por sí solo todos los efectos de estructura o parentesco. Registre las versiones de referencia, base de anotación y herramientas.
