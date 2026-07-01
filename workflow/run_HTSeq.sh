#!/usr/bin/env sh
# RNAseq analysis using HTSeq and edgeR
# Version 2.2
# Author: Tuo Zhang
# Date:2/20/2013
# Modification: support for both SR and PE runs (bwa)

workdir=/data/gc-core/yit2001/RNASeq/***

#gtf=/data/gc-core/yit2001/RNASeq/reference/M_tuberculosis_H37Rv/TB_H37RvMA/source/TB_H37RvMA.Rv_name.gtf
gtf=/data/gc-core/yit2001/RNASeq/reference/Ecoli_K-12_MG1655/source/EColi_NC_000913.3.gtf
# SR(1) or PE(2)
exp=2
cpu=8
mem="1G"
#strand=no
strand=reverse
#strand=yes

for folder in `ls -d Sample*`
#for folder in Sample_B1
do
	smp=${folder#Sample_}
	#if [ $smp == "Biotin_WT_bio_1" ]
	#then
	#	echo "Sample_${smp}...skipped."
	#	continue
	#fi
	echo Sample_$smp
	cd $workdir/Sample_$smp/
	if [ $exp -eq 1 ]
	then
		samtools view bam_out/${smp}_aligned_reads.bam |HTSeq-count-reads.sh ${gtf} genes.HTSeq.count ${strand} >logs/HTSeq-count-reads.log 2>&1
		gzip logs/HTSeq-count-reads.log
	elif [ $exp -eq 2 ]
	then
	       samtools sort -n -@ $cpu -m $mem -T sort.tmp -O sam bam_out/${smp}_aligned_reads.bam |HTSeq-count-reads.sh ${gtf}  genes.HTSeq.count ${strand} >logs/HTSeq-count-reads.log 2>&1
              	
	fi
done

