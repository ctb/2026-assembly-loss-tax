import glob

METAG, = glob_wildcards('trim/{acc}.trim.sig.zip')
METAG = list(METAG)[:10]
print(METAG)

DB_K31 = '/group/ctbrowngrp5/sourmash-db.new/gtdb-rs226/gtdb-rs226-k31.dna.rocksdb'
TAXDB = '/group/ctbrowngrp5/sourmash-db.new/gtdb-rs226/gtdb-rs226.lineages.sqldb'


rule all:
    input:
        expand('outputs/assem/{acc}.gather.csv', acc=METAG),
        expand('outputs/trim/{acc}.gather.csv', acc=METAG),
        expand('outputs/assem/{acc}.gather.with-lineages.csv', acc=METAG),
        expand('outputs/trim/{acc}.gather.with-lineages.csv', acc=METAG),
        expand('inflate/{acc}.trim.sig.zip', acc=METAG),
        
rule gather_assem_rs226:
    input:
        sig='assem/{acc}.megahit.fa.gz.sig',
        db=DB_K31,
    output:
        csv='outputs/assem/{acc}.gather.csv',
    shell: """
        sourmash gather {input.sig} {input.db} -k 31 --threshold-bp=0 \
           -o {output.csv}
    """

rule inflate_assem:
    input:
        sig='assem/{acc}.megahit.fa.gz.sig',
        metag='trim/{acc}.trim.sig.zip',
    output:
        'inflate/{acc}.trim.sig.zip',
    shell: """
        sourmash sig flatten {input.sig} -o - -k 31 | \
            sourmash sig inflate {input.metag} - -o {output}
    """

rule gather_trim_rs226:
    input:
        sig='trim/{acc}.trim.sig.zip',
        db=DB_K31,
    output:
        csv='outputs/trim/{acc}.gather.csv',
    shell: """
        sourmash gather {input.sig} {input.db} -k 31 --threshold-bp=0 \
           -o {output.csv}
    """

rule gather_annotate_rs226:
    input:
        csv='outputs/{dir}/{sample}.gather.csv',
        tax=TAXDB,
    output:
        csv='outputs/{dir}/{sample}.gather.with-lineages.csv',
    params:
        outdir='outputs/{dir}'
    shell: """
        sourmash tax annotate -g {input.csv} --output={params.outdir} \
           -t {input.tax}
    """

rule gather_convert_json:
    input:
        csv='outputs/tax/{sample}.{typ}.gather.with-lineages.csv',
    output:
        'outputs/tax/{sample}.{typ}.gather.json',
    shell: """
        taxburst -F tax_annotate {input.csv} --save-json {output}
    """
