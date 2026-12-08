BEGIN { RS=""; FS="é" }

{
	for (i = 1; i <= NF; i++)
	     printf("$%d = <%s>\n", i, $i)
	print NF
}
