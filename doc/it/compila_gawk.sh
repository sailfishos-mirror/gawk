
#
# prepara la versione PDF di un manuale Gawk,
# nella directory corrente
#
# compila_gawk.sh
# - senza parametri genera il libro gawk
#
# compila_gawk.sh gawkext
# - genera il manuale delle stensioni a gawk
#
# compila_gawk.sh pm-gawk
# - genera il manuale della memoria persistente
#
#
if [ "$1" == "" ]
then
	libro=gawk
else
	libro=$1
fi

if [ -s "$libro.texi" ]
then
	# rimuoviamo le tracce di un eventuale precedente invocazione
	rm -f $libro.cps $libro.cp $libro.aux $libro.fn $libro.ky $libro.log $libro.pg $libro.toc
	texi2pdf  $libro.texi 
else
	echo $0 [testo-senza-suffisso]
	echo # per default viene generato il manuale gawk
fi
