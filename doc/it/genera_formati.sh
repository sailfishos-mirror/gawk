:
# questo script, eseguito in questa directory
# genera tutti i formati della documentazione gawk
# che si possono ricavare a partire
# da gawk.texi, nella directory ./manual
#
# si invoca lo script che genera i vari formati
#
# senza parametri viene generato il libro gawk
# ma specificando come parametro gawkext oppure pm-gawk
# vengono generati i rispettivi manuali
if [ "$1" == "" ]
then
	./gendocs.sh gawk gawk
	exit
fi

if [ -s "$1.texi" ]
then
	./gendocs.sh $1 $1
else
	echo $0 [testo-senza-suffisso]
	echo per default viene generato il manuale gawk
fi
