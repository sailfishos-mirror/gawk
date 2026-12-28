BEGIN {
	inf = "+inf" + 0
	nan = "+nan" + 0

	if (inf == "")
		print "equal"
	else
		print "not equal"

	if (nan == "")
		print "equal"
	else
		print "not equal"
}
