# Makefile for GNU Awk test suite.
#
# Copyright (C) 1988-2026 the Free Software Foundation, Inc.
# 
# This file is part of GAWK, the GNU implementation of the
# AWK Programming Language.
# 
# GAWK is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 3 of the License, or
# (at your option) any later version.
# 
# GAWK is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
# 
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

# ============================================================================
# MS-DOS & OS/2 Notes: READ THEM!
# ============================================================================

# As of version 2.91, efforts to make this makefile run in MS-DOS and OS/2
# have started in earnest.  The following steps need to be followed in order 
# to run this makefile:
#
# 1. The first thing that you will need to do is to convert all of the 
#    files ending in ".ok" in the test directory, all of the files ending 
#    in ".good" (or ".goo") in the test/reg directory, and mmap8k.in from
#    having a linefeed to having carriage return/linefeed at the end of each
#    line. There are various public domain UNIX to DOS converters and any 
#    should work.  Alternatively, you can use diff instead of cmp--most 
#    versions of diff don't care about how the lines end.
#
# 2. You will need an sh-compatible shell.  Please refer to the "README.pc"
#    file in the README_d directory for information about obtaining a copy.
#    You will also need various UNIX utilities.  At a minimum, you will 
#    need: rm, tr, cmp (or diff, see above), cat, wc, and sh.  
#    You should also have a UNIX-compatible date program.
#
# The makefile has only been tested with dmake 3.8 and DJGPP Make 3.74 or
# later.  After making all of these changes, typing "dmake check extra"
# or "make check extra" (with DJGPP Make) should run successfully.

# The Bash shell (compiled with djgpp) works very well with the
# djgpp-compiled gawk.  It is currently the recommended shell to use
# for testing, along with DJGPP make.  See README.pc for 
# more information on OS/2 and DOS shells.

# You will almost certainly need to change some of the values (MACROS) 
# defined on the next few lines.  

# This won't work unless you have "sh" and set SHELL equal to it (Make 3.74
# or later which comes with DJGPP will work with SHELL=/bin/sh if you have
# sh.exe anywhere on your PATH).
#SHELL = e:\bin\sh.exe
SHELL = /bin/sh

# Point to gawk
AWKPROG = ../gawk.exe

# This business forces the locale to be C for running the tests,
# unless we override it to something else for testing.
#
# This can also be done in individual tests where we wish to
# check things specifically not in the C locale.

#
# And we set AWKLIBPATH to find the extension libraries we built.
LOCALES = LC_ALL=$${GAWKLOCALE:-C}
AWK = $(LOCALES) AWKLIBPATH=../extension GAWK_NO_MPFR_WARN=1 $(AWKPROG) $(GAWK_TEST_ARGS)

# Point $(LS) to a version of ls.exe that reports true Windows file
# index numbers, because this is what the readdir test expects.
# Otherwise, the readdir test will fail.  (The MSYS ls.exe doesn't
# report full index values.)
LS = ls.exe

# Set your cmp command here (you can use most versions of diff instead of cmp
# if you don't want to convert the .ok files to the DOS CR/LF format).
# This is also an issue for the "mmap8k" test.  If it fails, make sure that
# mmap8k.in has CR/LFs or that you've used diff.
#
# The following comment is for users of OSs which support long file names
# (such as Windows 95) for all versions of gawk (both 16 & 32-bit).
# If you use a shell which doesn't support long filenames, temporary files
# created by this makefile will be truncated by your shell.  "_argarra" is an
# example of this.  If $(CMP) is a DJGPP-compiled program, then it will fail
# because it looks for the long filename (eg. _argarray).  To fix this, you
# need to set LFN=n in your shell's environment.
# NOTE: Setting LFN in the makefile most probably won't help you because LFN
# needs to be an environment variable.
#CMP = cmp
# See the comment above for why you might want to set CMP to "env LFN=n diff"
#CMP = env LFN=n diff
#CMP = diff
CMP = diff -u
#CMP = gcmp
CMP_S = $(CMP) -q
#CMP_S = cmp -s

# cmp replacement program for PC where the error messages aren't
# exactly the same.  Should run even on old awk.
TESTOUTCMP = $(AWK) -f ../testoutcmp.awk

# Set your "cp," "mv," and "mkdir" commands here.  Note: DOS's copy must take
# forward slashes.
CP = cp
#CP = : && command -c copy
#CP  = command.com /c copy

#MV = cmd.exe /c ren
MV = mv

MKDIR = mkdir
#MKDIR = gmkdir
#MKDIR = : && command -c mkdir
#MKDIR  = command.com /c mkdir

# Set your unix-style date function here
#DATE = date
DATE = gdate

# Set sort command
SORT = sort
SORT2 = sort

# MS-DOS and OS/2 use ; as a PATH delimiter
PATH_SEPARATOR = ;

# Argument to -F to produce -F/, should be // for MinGW, / otherwise,
# because MSYS Bash converts a single slash to the equivalent Windows
# directory.
SLASH = /
#SLASH = //

# Non-default GREP_OPTIONS might fail the badargs test
export GREP_OPTIONS=

# Command that prints and/or changes the active codepage
CHCP1 = chcp.com
CHCP = $(CHCP1) > /dev/null

# ============================================================================
# You shouldn't need to modify anything below this line.
# ============================================================================

srcdir = .
abs_srcdir = .
abs_builddir = .
top_srcdir = "$(srcdir)"/..
abs_top_builddir = "$(top_srcdir)"

ORIGCP := $(subst Active code page:,, $(shell $(CHCP1)))

export CMP
# Get rid of core files when cleaning and generated .ok file
CLEANFILES = core core.* fmtspcl.ok

# try to keep these sorted. each letter starts a new line
BASIC_TESTS = \
	addcomma anchgsub anchor argarray argcasfile arrayind1 arrayind2 arrayind3 \
	arrayparm arrayprm2 arrayprm3 arrayref arrymem1 arryref2 arryref3 arryref4 \
	arryref5 arynasty arynocls aryprm1 aryprm2 aryprm3 aryprm4 aryprm5 aryprm6 \
	aryprm7 aryprm8 aryprm9 arysubnm aryunasgn asgext assignnumfield \
	assignnumfield2 assignnumfield3 awkpath \
	back89 backgsub badassign1 badbuild \
	badbyte \
	badbreak \
	callparam case-check childin clobber close_status closebad clsflnam \
	cmdlinefsbacknl cmdlinefsbacknl2 compare compare2 concat1 concat2 concat3 \
	concat4 concat5 convfmt \
	datanonl defref delargv delarpm2 delarprm delfunc dfacheck2 dfamb1 \
	dfastress divzero divzero2 dynlj \
	elemnew5 elemnew6 eofsplit eofsrc1 escapebrace exit2 exitval1 exitval2 \
	exitval3 fcall_exit \
	fcall_exit2 fieldassign fieldindex fldchg fldchgnf fldterm fmtmix fnamedat \
	fnarray fnarray2 fnaryscl fnasgnm fnmisc fordel forref forsimp fsbs fscaret \
	fsonemb \
	fsnul1 fsrs fsspcoln fstabplus funsemnl funsmnam funstack \
	getline getline2 getline3 getline4 getline5 getlnbuf getlnfa getnr2tb \
	getnr2tm greek-equiv greek-utf gsubasgn gsubnulli18n gsubtest gsubtst2 \
	gsubtst3 gsubtst4 gsubtst5 gsubtst6 gsubtst7 gsubtst8 \
	gsubtst9 \
	hex hex2 hex3 hsprint \
	inpref inputred intest intprec iobug1 \
	inf-nan-str \
	leaddig leadnl litoct longsub longwrds \
	manglprm match4 match5 matchbadarg1 matchbadarg2 matchuninitialized \
	math membug1 memleak memleak4 messages minusstr mmap8k \
	nasty nasty2 negexp negrange nested nfldstr nfloop nfneg nfset nlfldsep \
	negexp2 \
	nlinstr nlstrina noeffect nofile nofmtch noloop1 noloop2 nonl noparms \
	nors nulinsrc nulrsend numindex numrange numstr1 numsubstr \
	octsub ofmt ofmta ofmtbig ofmtfidl ofmts ofmtstrnum ofs1 onlynl opasnidx \
	opasnslf \
	paramasfunc1 paramasfunc2 paramdup paramres paramtyp paramuninitglobal \
	paramtyp2 \
	parse1 parsefld parseme pcntplus posix-inf posix2008sub posix_compare \
	prdupval prec printf-corners printf0 printf1 printfchar prmarscl \
	prmreuse prt1eval prtoeval \
	rand randtest range1 range2 readbuf rebrackloc rebt8b1 rebuild redfilnm \
	regeq regex3minus regexpbad regexpbrack regexpbrack2 regexpbrack3 \
	regexprange regexpuparrow regrange reindops reparse resplit rri1 rs \
	rscompat rsnul1nl rsnulbig rsnulbig2 rsnullre rsnulw rstest1 rstest2 \
	rstest3 rstest4 rstest5 rswhite \
	scalar sclforin sclifin setrec0 setrec1 shortest-match sigpipe1 sortempty \
	sortglos spacere splitany splitargv splitarr splitdef splitvar splitwht \
	splitwht2 status-close strcat1 strfieldnum strnum1 strnum2 strsubscript \
	strtod subamp subback subi18n subsepnm subslash substr swaplns synerr1 \
	synerr2 synerr3 \
	tailrecurse tradanch trailbs tweakfld uninit2 uninit3 uninit4 uninit5 \
	uninitialized unterm uparrfs uplus uplus2 \
	wideidx wideidx2 widesub widesub2 widesub3 widesub4 wjposer1 \
	zero2 zeroe0 zeroflag

UNIX_TESTS = \
	fflush getlnhd localenl pid pipeio1 pipeio2 poundbang rtlen rtlen01 \
	space strftlng

GAWK_EXT_TESTS = \
	aadelete1 aadelete2 aarray1 aasort aasorti ar2fn_elnew_sc \
	ar2fn_elnew_sc2 ar2fn_fmod ar2fn_unxptyp_aref ar2fn_unxptyp_val \
	argtest arraysort arraysort2 arraytype asortbool asortsymtab \
	backw badargs beginfile1 beginfile2 binmode1 \
	charasbytes clos1way clos1way2 clos1way3 clos1way4 clos1way5 \
	clos1way6 colonwarn crlf csv1 csv2 csv3 csvodd \
	csv4 \
	dbugarray1 dbugarray2 dbugarray3 dbugarray4 dbugeval dbugeval2 \
	dbugeval3 dbugeval4 dbugtypedre1 dbugtypedre2 delmessy delsub \
	dbugbadcmd dbugbreak \
	devfd devfd1 devfd2 dfacheck1 dumpvars \
	elemnew1 elemnew2 elemnew3 elemnew4 equiv errno exit \
	elemnew7 \
	fieldwdth forcenum fpat1 fpat2 fpat3 fpat4 fpat5 fpat6 fpat7 fpat8 \
	fpat9 fpatnull fsfwfs functab1 functab2 functab3 functab6 funlen \
	fwtest fwtest2 fwtest3 fwtest4 fwtest5 fwtest6 fwtest7 fwtest8 \
	genpot gensub gensub2 gensub3 gensub4 gensub5 getlndir gnuops2 \
	gnuops3 gnureops gsubind \
	hexfloat \
	icasefs icasers id igncdym igncfs ignrcas2 ignrcas4 ignrcase \
	incdupe incdupe2 incdupe3 incdupe4 incdupe5 incdupe6 incdupe7 \
	include include2 indirectbuiltin indirectbuiltin3 indirectbuiltin4 \
	indirectbuiltin5 indirectbuiltin6 indirectcall indirectcall2 \
	indirectbuiltin7 indirectbuiltin8 indirectbuiltin9 \
	indirectbuiltin10 \
	indirectcall3 intarray iolint isarrayunset \
	lint lintexp lintindex lintint lintlength lintplus lintplus2 lintplus3 \
	lintindexarr \
	lintset lintsubarray linttypeof lintwarn \
	manyfiles match1 match2 match3 mdim1 mdim2 mdim3 mdim4 mdim5 mdim6 mdim7 \
	mdim8 mdim9 memleak2 memleak3 mixed1 mktime modifiers muldimposix \
	nastyparm negtime next nondec nondec2 nonfatal1 nonfatal2 nonfatal3 \
	nsawk1a nsawk1b nsawk1c nsawk2a nsawk2b nsbad nsbad2 nsbad3 nsbad_cmd \
	nsforloop nsfuncrecurse nsidentifier nsindirect1 nsindirect2 nsprof1 \
	nsprof2 nsprof3 octdec patsplit \
	nsub \
	posix printfbad1 printfbad2 printfbad3 printfbad4 printhuge procinfs \
	profile0 profile1 profile2 profile3 profile4 profile5 profile6 \
	profile7 profile8 profile9 profile10 profile11 profile12 profile13 \
	profile14 profile15 profile16 profile17 pty1 pty2 \
	re_test rebuf regexsub reginttrad regnul1 regnul2 regx8bit reint \
	regexnest \
	reint2 rsgetline rsglstdin rsstart1 rsstart2 rsstart3 rstest6 \
	sandbox1 shadow shadowbuiltin sortfor sortfor2 sortu sourcesplit \
	split_after_fpat splitarg4 strftfld strftime strtonum strtonum1 \
	stupid1 stupid2 stupid3 stupid4 stupid5 switch2 symtab1 symtab2 \
	symtab3 symtab4 symtab5 symtab6 symtab7 symtab8 symtab9 symtab10 \
	symtab11 symtab12 \
	symtab13 \
	switch3 \
	strftime2 \
	timeout typedregex1 typedregex2 typedregex3 typedregex4 \
	typedregex5 typedregex6 typeof1 typeof2 typeof3 typeof4 typeof5 \
	typeof6 typeof7 typeof8 typeof9 \
	unicode1 \
	watchpoint1

ARRAYDEBUG_TESTS = arrdbg
EXTRA_TESTS = inftest regtest
INET_TESTS = inetdayt inetecht
MACHINE_TESTS = double1 double2 inf-nan-torture intformat
LOCALE_CHARSET_TESTS = \
	asort asorti backbigs1 backsmalls1 backsmalls2 commas fmttest fnarydel \
	commas2 \
	fnparydl greek-8bit jarebug lc_num1 mbfw1 mbprintf1 mbprintf2 mbprintf3 \
	mbprintf4 mbprintf5 mbstr1 mbstr2 mtchi18n mtchi18n2 nlstringtest rebt8b2 \
	rtlenmb sort1 sprintfc

SHLIB_TESTS = \
	apiterm filefuncs fnmatch fork fork2 fts functab4 functab5 \
	getfile indirectbuiltin2 inplace1 inplace2 inplace2bcomp inplace3 \
	inplace3bcomp ordchr ordchr2 readall readdir readdir_retest \
	readdir_test readfile readfile2 revout revtwoway rwarray \
	nsextlint \
	testext time


# List of the tests which should be run with --debug option:
NEED_DEBUG = dbugtypedre1 dbugtypedre2 dbugeval2 dbugeval3 dbugeval4 \
	     dbugarray1 dbugarray2 dbugarray3 dbugarray4


# List of the tests which should be run with --lint option:
NEED_LINT = \
	divzero defref fmtspcl lintexp lintindex lintint lintlength \
	lintplus lintplus2 lintplus3 lintwarn noeffect nofmtch nonl \
	shadow uninit2 lintsubarray linttypeof uninit3 uninit4 \
	nsextlint lintindexarr \
	uninit5 uninitialized


# List of tests that must be run with -M
NEED_MPFR = \
	mpfranswer42 mpfrbigint mpfrbigint2 mpfrcase mpfrcase2 \
	mpfrexprange mpfrfield mpfrieee mpfrmemok1 mpfrnegzero \
	mpfrnegzero2 mpfrnonum mpfrnr mpfrrem mpfrrnd mpfrrndeval \
	mpfrsort mpfrsqrt mpfrstrtonum mpfruplus mpgforcenum


# List of tests that need --non-decimal-data
NEED_NONDEC = mpfrbigint2 nondec2 intarray forcenum

# List of tests that need --posix
NEED_POSIX = escapebrace printf0 posix2008sub paramasfunc1 paramasfunc2 \
	     posix-inf \
	     muldimposix posix_compare rscompat


# List of tests that need --pretty-print
NEED_PRETTY = \
	lintplus2 nsprof1 nsprof2 nsprof3 profile4 profile5 profile8 \
	profile9 profile10 profile11 profile13 profile14 profile15 \
	profile16 profile17


# List of tests that need --sandbox
NEED_SANDBOX = sandbox1

# List of tests that need --traditional
NEED_TRADITIONAL = litoct tradanch

# List of tests that need the PMA allocator and a backing file
NEED_PMA = pma

# List of tests that need --csv
NEED_CSV = csv1 csv2 csv3 csv4 csvodd

# Lists of tests that run a shell script
RUN_SHELL = exit fflush localenl modifiers next randtest rtlen rtlen01

# Lists of tests that need particular locales
NEED_LOCALE_C = \
	clos1way gsubtst6 range2

NEED_LOCALE_EN = \
	mbprintf5 \
	commas2 \
	fsonemb \
	gsubtst9 \
	backbigs1 backsmalls1 backsmalls2 case-check commas concat4 dfamb1 greek-equiv \
	greek-utf gsubnulli18n ignrcas2 lc_num1 mbfw1 mbprintf1 mbprintf3 mbprintf4 \
	mbstr1 mbstr2 mtchi18n2 ordchr posix_compare printhuge reint2 rri1 subamp \
	subi18n unicode1 wideidx wideidx2 widesub widesub2 widesub3 widesub4


# NEED_LOCALE_FR =
NEED_LOCALE_GR = greek-8bit
NEED_LOCALE_JP = mbprintf2
NEED_LOCALE_RU = mtchi18n

# List of tests that fail on MinGW
EXPECTED_FAIL_MINGW = \
	clos1way6 close_status dbugeval4 \
	devfd devfd1 devfd2 errno exitval2 fork fork2 fts functab5 \
	getfile getlnhd inetdayt inetecht \
	inf-nan-torture iolint \
	pid pipeio2 pty1 pty2 rstest4 \
	rstest5 status-close timeout


# List of the files that appear in manual tests or are for reserve testing:
GENTESTS_UNUSED = \
	Makefile.in check_retest.awk checknegtime.awk dtdgport.awk eofsrc1a.awk \
	eofsrc1b.awk fix-fmtspcl.awk fmtspcl.awk fmtspcl.tok \
	gtlnbufv.awk hello.awk inchello.awk inclib.awk inplace.1.in \
	inplace.2.in inplace.in nsawk1.awk nsawk2.awk printfloat.awk \
	readall1.awk readall2.awk readdir0.awk valgrind.awk xref.awk


# List of tests on MinGW that need a different cmp program
NEED_TESTOUTCMP = \
	assignnumfield3 beginfile2 double2 exit fmtmix fmttest hexfloat \
	hsprint posix printf-corners profile5 space



# Message stuff is to make it a little easier to follow.
# Make the pass-fail last and dependent on others to avoid
# spurious errors if `make -j' in effect.
check:	env-check \
	msg \
	printlang \
	basic-msg-start  basic           basic-msg-end \
	unix-msg-start   unix-tests      unix-msg-end \
	extend-msg-start gawk-extensions arraydebug-tests extend-msg-end \
	charset-tests-all \
	shlib-msg-start  shlib-tests     shlib-msg-end \
	mpfr-msg-start   mpfr-tests      mpfr-msg-end \
	pma-msg-start    pma-tests       pma-msg-end \
	machine-msg-start machine-tests machine-msg-end cleanup-codepage
	@-$(MAKE) pass-fail || { $(MAKE) diffout; exit 1; }

basic:	$(BASIC_TESTS)

unix-tests: $(UNIX_TESTS)

gawk-extensions: $(GAWK_EXT_TESTS)

charset-tests-all:
	@-case `uname` in \
	*MINGW*) \
		$(MAKE) charset-msg-start charset-tests charset-msg-end ;; \
	*) \
		if locale -a | grep -i 'en_US.UTF.*8' > /dev/null && \
		   locale -a | grep -i 'fr_FR.UTF.*8' > /dev/null && \
		   locale -a | grep -i 'ru_RU.UTF.*8' > /dev/null && \
		   locale -a | grep -i 'ja_JP.UTF.*8' > /dev/null && \
		   locale -a | grep -i 'ELL_GRC' > /dev/null ; \
		then \
			$(MAKE) charset-msg-start charset-tests charset-msg-end; \
		else \
			echo %%%%%%%%%% Inadequate locale support: skipping charset tests. ; \
			echo %%%%%%%%%% At least ENU_USA, FRA_FRA, RUS_RUS, JPN_JPN and ELL_GRC are needed. ; \
		fi ;; \
	esac

charset-tests: $(LOCALE_CHARSET_TESTS)

extra:	$(EXTRA_TESTS) inet

inet:	inetmesg $(INET_TESTS)

machine-tests: $(MACHINE_TESTS)

# The blank between ' and /MPFR/ is for running tests on Windows under
# MSYS, which thinks /MPFR is a Unix-style file name and converts it
# to Windows format, butchering it in the process.  Likewise for /API/
# in the next shlib-tests.
mpfr-tests:
	@-if $(AWK) --version | $(AWK) ' /MPFR/ { exit 1 }' ; then \
	echo MPFR tests not supported on this system ; \
	else $(MAKE) $(NEED_MPFR) ; \
	fi

arraydebug-tests:
	@-if echo $(CFLAGS) | grep ARRAYDEBUG > /dev/null ; then \
	$(MAKE) $(ARRAYDEBUG_TESTS) ; \
	else echo gawk is not compiled to support the array debug tests ; \
	fi

shlib-tests:
	@-if $(AWK) --version | $(AWK) ' /API/ { exit 1 }' ; then \
	echo dynamic extension tests not supported on this system ; \
	else $(MAKE) shlib-real-tests ; \
	fi

shlib-real-tests: $(SHLIB_TESTS)

cleanup-codepage:
	@-$(CHCP) $(ORIGCP)

env-check:
	@-if [ "$$GAWK_PERSIST_FILE" != "" ]; then \
	echo ; \
	echo '**********************************************************************************' ; \
	echo '* Please remove GAWK_PERSIST_FILE from the environment before running the tests. *' ; \
	echo '**********************************************************************************' ; \
	echo ; \
	exit 1; \
	fi

pma-msg-start:
	@-echo "======== Starting PMA tests ========"

pma-msg-end:
	@-echo "======== Done with PMA tests ========"

pma-tests:
	@-if $(AWK) --version | $(AWK) ' /PMA/ { exit 1 }' ; then \
	echo PMA tests not supported on this system ; \
	else \
	$(MAKE) makepmafile ; \
	./makepmafile ; \
	$(MAKE) $(NEED_PMA) ; \
	fi; \
	$(RM) -f makepmafile

makepmafile: makepmafile.c
	$(CC) $(srcdir)/makepmafile.c -o $@

pma:
	@echo $@; $(CHCP) $(ORIGCP)
	@GAWK_PERSIST_FILE=test.pma $(AWK) 'BEGIN { print ++i }' > _$@ 2>&1
	@GAWK_PERSIST_FILE=test.pma $(AWK) 'BEGIN { print ++i }' >> _$@ 2>&1
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"
	@-$(RM) -f test.pma

msg::
	@echo ''
	@echo 'Any output from "$(CMP)" is bad news, although some differences'
	@echo 'in floating point values are probably benign -- in particular,'
	@echo 'some systems may omit a leading zero and the floating point'
	@-echo 'precision may lead to slightly different output in a few cases.'

printlang::
	@-$(AWK) -f "$(srcdir)"/printlang.awk
	@-$(CHCP1)

basic-msg-start:
	@-echo "======== Starting basic tests ========"

basic-msg-end:
	@-echo "======== Done with basic tests ========"

unix-msg-start:
	@-echo "======== Starting Unix tests ========"

unix-msg-end:
	@-echo "======== Done with Unix tests ========"

extend-msg-start:
	@-echo "======== Starting gawk extension tests ========"

extend-msg-end:
	@-echo "======== Done with gawk extension tests ========"

machine-msg-start:
	@echo "======== Starting machine-specific tests ========"
	@-echo "If any of these tests fail, don't worry too much."

machine-msg-end:
	@-echo "======== Done with machine-specific tests ========"

charset-msg-start:
	@echo "======== Starting tests that can vary based on character set or locale support ========"
	@echo "**************************************************************************"
	@echo "* Some or all of these tests may fail if you have inadequate or missing  *"
	@echo "* locale support. At least ENU_USA, FRA_FRA, RUS_RUS,        *"
	@echo "* JPN_JPN and ELL_GRC are needed.  However, if you see   *"
	@echo "* this message, the Makefile thinks you have  what you need ...          *"
	@-echo "**************************************************************************"

charset-msg-end:
	@-echo "======== Done with tests that can vary based on character set or locale support ========"

shlib-msg-start:
	@-echo "======== Starting dynamic extension tests ========"

shlib-msg-end:
	@-echo "======== Done with dynamic extension tests ========"

mpfr-msg-start:
	@-echo "======== Starting MPFR tests ========"

mpfr-msg-end:
	@-echo "======== Done with MPFR tests ========"

# This test is a PITA because increasingly, /tmp is getting
# mounted noexec.  So, we'll test it locally.  Sigh.
#
# More PITA; some systems have medium short limits on #! paths,
# so this can still fail
poundbang::
	@echo $@; $(CHCP) $(ORIGCP)
	@sed "s;/tmp/gawk;`pwd`/$(AWKPROG);" < "$(srcdir)"/poundbang.awk > ./_pbd.awk
	@chmod +x ./_pbd.awk
	@-if ./_pbd.awk "$(srcdir)"/poundbang.awk > _`basename $@` ; \
	then : ; \
	else \
		sed "s;/tmp/gawk;$(AWKPROG);" < "$(srcdir)"/poundbang.awk > ./_pbd.awk ; \
		chmod +x ./_pbd.awk ; \
		LC_ALL=$${GAWKLOCALE:-C} LANG=$${GAWKLOCALE:-C} ./_pbd.awk "$(srcdir)"/poundbang.awk > _`basename $@`;  \
	fi
	@-$(CMP) "$(srcdir)"/poundbang.awk _`basename $@` && rm -f _`basename $@` _pbd.awk

messages::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/messages.awk >_out2 2>_out3 || echo EXIT CODE: $$? >> _$@
	@-$(CMP) "$(srcdir)"/out1.ok _out1 && $(CMP) "$(srcdir)"/out2.ok _out2 && $(CMP) "$(srcdir)"/out3.ok _out3 && rm -f _out1 _out2 _out3

argarray::
	@echo $@; $(CHCP) $(ORIGCP)
	@cp "$(srcdir)"/argarray.in ./argarray.input
	@-TEST=test echo just a test | $(AWK) -f "$(srcdir)"/argarray.awk ./argarray.input - >_$@ || echo EXIT CODE: $$? >> _$@
	@-rm -f ./argarray.input
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regtest::
	@echo $@; $(CHCP) $(ORIGCP)
	@echo 'Some of the output from regtest is very system specific, do not'
	@echo 'be distressed if your output differs from that distributed.'
	@echo 'Manual inspection is called for.'
	@-AWK=$(AWKPROG) "$(srcdir)"/regtest.sh

manyfiles::
	@echo $@; $(CHCP) $(ORIGCP)
	@rm -rf junk
	@mkdir junk
	@-$(AWK) 'BEGIN { for (i = 1; i <= 1030; i++) print i, i}' >_$@
	@-$(AWK) -f "$(srcdir)"/manyfiles.awk _$@ _$@ || echo EXIT CODE: $$? >> _$@
	@-wc -l junk/* | $(AWK) '$$1 != 2' | wc -l | sed "s/  *//g" > _$@
	@-rm -rf junk
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

compare::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/compare.awk 0 1 "$(srcdir)"/compare.in >_$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

inftest::
	@echo $@; $(CHCP) $(ORIGCP)
	@echo This test is very machine specific...
	@-$(AWK) -f "$(srcdir)"/inftest.awk | sed "s/inf/Inf/g" >_$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arrdbg:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk 2>&1 | grep -v memory: >_$@ || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

getline2::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/getline2.awk "$(srcdir)"/getline2.awk "$(srcdir)"/getline2.awk >_$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

awkpath::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)$(PATH_SEPARATOR)$(srcdir)/lib" $(AWK) -f awkpath.awk >_$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

argtest::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/argtest.awk -x -y abc >_$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

badargs::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f 2>&1 | grep -v patchlevel >_$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

strftime::
	@echo $@; $(CHCP) $(ORIGCP)
	@TZ=GMT0; export TZ; \
	$(AWK) -v OUTPUT=_$@ -v DATECMD="$(DATE)" -f "$(srcdir)"/strftime.awk || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)" && $(RM) $@.ok

devfd::
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-$(AWK) 1 /dev/fd/4 /dev/fd/5 4<"$(srcdir)"/devfd.in4 5<"$(srcdir)"/devfd.in5 >_$@ 2>&1 || echo EXIT CODE: $$? >> _$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

# This cannot be autogenerated; we want it to read the input name
# on the command line. Autogenerated recipes use "<" for the input.
errno:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

tweakfld::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/tweakfld.awk "$(srcdir)"/tweakfld.in >_$@ || echo EXIT CODE: $$? >> _$@
	@-rm -f errors.cleanup
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

# AIX /bin/sh exec's the last command in a list, therefore issue a ":"
# command so that pid.sh is fork'ed as a child before being exec'ed.
pid::
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" AWK=$(AWKPROG) $(SHELL) "$(srcdir)"/pid.sh $$$$ > _`basename $@` ; :
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

strftlng::
	@echo $@; $(CHCP) $(ORIGCP)
	@-TZ=UTC; export TZ; $(AWK) -f "$(srcdir)"/strftlng.awk >_$@
	@-if $(CMP) "$(srcdir)"/strftlng.ok _$@ >/dev/null 2>&1 ; then : ; else \
	TZ=UTC0; export TZ; $(AWK) -f "$(srcdir)"/strftlng.awk >_$@ ; \
	fi
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nors::
	@echo $@; $(CHCP) $(ORIGCP)
	@-echo A B C D E | tr -d '\12\15' | $(AWK) '{ print $$NF }' - "$(srcdir)"/nors.in > _$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fmtspcl.ok: fmtspcl.tok Makefile fix-fmtspcl.awk
	@$(AWK) -v "sd=$(srcdir)" -f "$(srcdir)/fix-fmtspcl.awk" < "$(srcdir)"/fmtspcl.tok > $@ 2>/dev/null

rebuf::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKBUFSIZE=4096 AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rsglstdin:: 
	@echo $@; $(CHCP) $(ORIGCP)
	@-cat  "$(srcdir)"/rsgetline.in | AWKPATH="$(srcdir)" $(AWK) -f rsgetline.awk >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

pipeio1::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/pipeio1.awk >_$@ || echo EXIT CODE: $$? >> _$@
	@-rm -f test1 test2
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

pipeio2::
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-$(AWK) -v SRCDIR="$(srcdir)" -f "$(srcdir)"/pipeio2.awk >_$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

clobber::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/clobber.awk >_$@ || echo EXIT CODE: $$? >> _$@
	@-$(CMP) "$(srcdir)"/clobber.ok seq && $(CMP) "$(srcdir)"/clobber.ok _$@ && rm -f _$@
	@-rm -f seq

arynocls::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -v INPUT="$(srcdir)"/arynocls.in -f arynocls.awk >_$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

getlnbuf::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f getlnbuf.awk "$(srcdir)"/getlnbuf.in > _$@ || echo EXIT CODE: $$? >> _$@
	@-AWKPATH="$(srcdir)" $(AWK) -f gtlnbufv.awk "$(srcdir)"/getlnbuf.in > _2$@ || echo EXIT CODE: $$? >> _$@
	@-$(CMP) "$(srcdir)"/getlnbuf.ok _$@ && $(CMP) "$(srcdir)"/getlnbuf.ok _2$@ && rm -f _$@ _2$@

inetmesg::
	@echo These tests only work if your system supports the services
	@echo "'discard'" at port 9 and "'daytimed'" at port 13. Check your
	@-echo file /etc/services and do "'netstat -a'".

inetecht::
	@echo Expect $@ to fail with MinGW.
	@echo This test is for establishing TCP connections
	@-$(AWK) 'BEGIN {print "" |& "/inet/tcp/0/127.0.0.1/9"}'

inetdayt::
	@echo Expect $@ to fail with MinGW.
	@echo This test is for bidirectional TCP transmission
	@-$(AWK) 'BEGIN { print "" |& "/inet/tcp/0/127.0.0.1/13"; \
	"/inet/tcp/0/127.0.0.1/13" |& getline; print $0}'

redfilnm::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/redfilnm.awk srcdir="$(srcdir)" "$(srcdir)"/redfilnm.in >_$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

space::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f ' ' "$(srcdir)"/space.awk >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@ || echo EXIT CODE: $$? >> _$@
	@-CMP="$(TESTOUTCMP)" $(srcdir)/checkmany.sh "$@" "$(srcdir)"

rsnulbig::
	@echo $@; $(CHCP) $(ORIGCP)
	@ : Suppose that block size for pipe is at most 128kB:
	@-$(AWK) 'BEGIN { for (i = 1; i <= 128*64+1; i++) print "abcdefgh123456\n" }' 2>&1 | \
	$(AWK) 'BEGIN { RS = ""; ORS = "\n\n" }; { print }' 2>&1 | \
	$(AWK) ' /^[^a]/; END{ print NR }' >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rsnulbig2::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) 'BEGIN { ORS = ""; n = "\n"; for (i = 1; i <= 10; i++) n = (n n); \
		for (i = 1; i <= 128; i++) print n; print "abc\n" }' 2>&1 | \
		$(AWK) 'BEGIN { RS = ""; ORS = "\n\n" };{ print }' 2>&1 | \
		$(AWK) ' /^[^a]/; END { print NR }' >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

# This test makes sure gawk exits with a zero code.
# Thus, unconditionally generate the exit code.
exitval1::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/exitval1.awk >_$@ 2>&1; echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fsspcoln::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/$@.awk 'FS=[ :]+' "$(srcdir)"/$@.in >_$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rsstart3::
	@echo $@; $(CHCP) $(ORIGCP)
	@-head "$(srcdir)"/rsstart1.in | $(AWK) -f "$(srcdir)"/rsstart2.awk >_$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

# FIXME: Gentests can't really deal with something that is both a shell script
# and requires a locale. We might can fix that ...
rtlenmb::
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE ; $(CHCP) 65001; \
	"$(srcdir)"/rtlen.sh >_$@ || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nofile::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) '{}' no/such/file >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

binmode1::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -v BINMODE=3 'BEGIN { print BINMODE }' >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

devfd1::
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-$(AWK) -f "$(srcdir)"/$@.awk 4< "$(srcdir)"/devfd.in1 5< "$(srcdir)"/devfd.in2 >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

# The program text is the '1' which will print each record. How compact can you get?
devfd2::
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-$(AWK) 1 /dev/fd/4 /dev/fd/5 4< "$(srcdir)"/devfd.in1 5< "$(srcdir)"/devfd.in2 >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mixed1::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f /dev/null --source 'BEGIN {return junk}' >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

printfbad2: printfbad2.ok
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) --lint -f "$(srcdir)"/$@.awk "$(srcdir)"/$@.in 2>&1 | sed 's;$(srcdir)/;;g' >_$@ || echo EXIT CODE: $$?  >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

beginfile1::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk "$(srcdir)"/$@.awk . ./no/such/file Makefile  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

beginfile2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-( cd "$(srcdir)" && LC_ALL=C AWK="$(abs_builddir)/$(AWKPROG)" $(abs_srcdir)/$@.sh $(abs_srcdir)/$@.in ) > _$@ 2>&1 || echo EXIT CODE: $$? >> _$@
	@-CMP="$(TESTOUTCMP)" $(srcdir)/checkmany.sh "$@" "$(srcdir)"

dumpvars::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --dump-variables 1 < "$(srcdir)"/$@.in >/dev/null 2>&1 || echo EXIT CODE: $$? >>_$@ || echo EXIT CODE: $$? >> _$@
	@grep -v ENVIRON < awkvars.out | grep -v PROCINFO > _$@; rm awkvars.out
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile0:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) --profile=ap-$@.out -f "$(srcdir)"/$@.awk "$(srcdir)"/$@.in > /dev/null
	@-sed 1,2d < ap-$@.out > _$@; rm ap-$@.out
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/xref.awk "$(srcdir)"/dtdgport.awk > _$@.out1
	@-$(AWK) --pretty-print=ap-$@.out -f "$(srcdir)"/xref.awk
	@-$(AWK) -f ./ap-$@.out "$(srcdir)"/dtdgport.awk > _$@.out2 ; rm ap-$@.out
	@-$(CMP) _$@.out1 _$@.out2 && rm _$@.out[12] || { echo EXIT CODE: $$? >>_$@ ; \
	cp "$(srcdir)"/dtdgport.awk $@.ok ; }

profile2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) --profile=ap-$@.out -v sortcmd=$(SORT) -f "$(srcdir)"/xref.awk "$(srcdir)"/dtdgport.awk > /dev/null
	@-sed 1,2d < ap-$@.out > _$@; rm ap-$@.out
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) --profile=ap-$@.out -f "$(srcdir)"/$@.awk > /dev/null
	@-sed 1,2d < ap-$@.out > _$@; rm ap-$@.out
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --pretty=_$@ -f $@.awk 2> _$@.err
	@-cat _$@.err >> _$@ ; rm -f _$@.err
	@-CMP="$(TESTOUTCMP)" $(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) --profile=ap-$@.out -f "$(srcdir)"/$@.awk > /dev/null
	@-sed 1,2d < ap-$@.out > _$@; rm ap-$@.out
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile7:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) --profile=ap-$@.out -f "$(srcdir)"/$@.awk > /dev/null
	@-sed 1,2d < ap-$@.out > _$@; rm ap-$@.out
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile12:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) --profile=ap-$@.out -f "$(srcdir)"/$@.awk "$(srcdir)"/$@.in > _$@ 2>&1 || echo EXIT CODE: $$? >> _$@
	@-rm ap-$@.out
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrieee:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -M -vPREC=double -f "$(srcdir)"/$@.awk > _$@ 2>&1 || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrexprange:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -M -vPREC=53 -f "$(srcdir)"/$@.awk > _$@ 2>&1 || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrrnd:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -M -vPREC=53 -f "$(srcdir)"/$@.awk > _$@ 2>&1 || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrsort:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -M -vPREC=53 -f "$(srcdir)"/$@.awk > _$@ 2>&1 || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfruplus:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -M -f "$(srcdir)"/uplus.awk > _$@ 2>&1 || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfranswer42:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -M -f "$(srcdir)"/$@.awk > _$@ 2>&1 || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrmemok1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -p- -M -f "$(srcdir)"/$@.awk 2>&1 | grep -v 'gawk profile, created' > _$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrsqrt:
	@-if $(AWK) --version | $(AWK) ' /API/ { exit 1 }' ; then \
	true ; \
	else \
	echo $@ ; \
	$(AWK) -M -f "$(srcdir)"/$@.awk > _$@ 2>&1 || echo EXIT CODE: $$? >> _$@ ; \
	$(srcdir)/checkmany.sh "$@" "$(srcdir)" ; \
	fi

jarebug::
	@echo $@; $(CHCP) $(ORIGCP)
	@-"$(srcdir)"/$@.sh "$(AWKPROG)" "$(srcdir)"/$@.awk "$(srcdir)"/$@.in "_$@" || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ordchr2::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) --load ordchr 'BEGIN {print chr(ord("z"))}' >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

# N.B. If the test fails, create readfile.ok so that "make diffout" will work
readfile::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -l readfile 'BEGIN {printf "%s", readfile("$(srcdir)/Makefile.am")}' >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(CMP) "$(srcdir)/Makefile.am" _$@ && rm -f _$@ || cp -p "$(srcdir)/Makefile.am" $@.ok

readfile2::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/$@.awk "$(srcdir)"/$@.awk "$(srcdir)"/readdir.awk > _$@ || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsawk1a::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/nsawk1.awk > _$@ || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsawk1b::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -v I=fine -f "$(srcdir)"/nsawk1.awk > _$@ || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsawk1c::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -v awk::I=fine -f "$(srcdir)"/nsawk1.awk > _$@ || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsawk2a::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -v I=fine -f "$(srcdir)"/nsawk2.awk > _$@ || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsawk2b::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -v awk::I=fine -f "$(srcdir)"/nsawk2.awk > _$@ || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

include2::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --include inclib 'BEGIN {print sandwich("a", "b", "c")}' >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

incdupe::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --lint -i inclib -i inclib.awk 'BEGIN {print sandwich("a", "b", "c")}' >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

incdupe2::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --lint -f inclib -f inclib.awk >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

incdupe3::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --lint -f hello -f hello.awk >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

incdupe4::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --lint -f hello -i hello.awk >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

incdupe5::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --lint -i hello -f hello.awk >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

incdupe6::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --lint -i inchello -f hello.awk >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

incdupe7::
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --lint -f hello -i inchello >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

inplace1::
	@echo $@; $(CHCP) $(ORIGCP)
	@-cp "$(srcdir)"/inplace.1.in _$@.1
	@-cp "$(srcdir)"/inplace.2.in _$@.2
	@->_$@
	@-AWKPATH="$(srcdir)"/../awklib/eg/lib $(AWK) -i inplace 'BEGIN {print "before"} {gsub(/foo/, "bar"); print} END {print "after"}' _$@.1 - _$@.2 < "$(srcdir)"/inplace.in >>_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"
	@-$(CMP) "$(srcdir)"/$@.1.ok _$@.1 && rm -f _$@.1
	@-$(CMP) "$(srcdir)"/$@.2.ok _$@.2 && rm -f _$@.2

inplace2::
	@echo $@; $(CHCP) $(ORIGCP)
	@-cp "$(srcdir)"/inplace.1.in _$@.1
	@-cp "$(srcdir)"/inplace.2.in _$@.2
	@>_$@
	@-AWKPATH="$(srcdir)"/../awklib/eg/lib $(AWK) -i inplace -v inplace::suffix=.bak 'BEGIN {print "before"} {gsub(/foo/, "bar"); print} END {print "after"}' _$@.1 - _$@.2 < "$(srcdir)"/inplace.in >>_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"
	@-$(CMP) "$(srcdir)"/$@.1.ok _$@.1 && rm -f _$@.1
	@-$(CMP) "$(srcdir)"/$@.1.bak.ok _$@.1.bak && rm -f _$@.1.bak
	@-$(CMP) "$(srcdir)"/$@.2.ok _$@.2 && rm -f _$@.2
	@-$(CMP) "$(srcdir)"/$@.2.bak.ok _$@.2.bak && rm -f _$@.2.bak

inplace2bcomp::
	@echo $@; $(CHCP) $(ORIGCP)
	@-cp "$(srcdir)"/inplace.1.in _$@.1
	@-cp "$(srcdir)"/inplace.2.in _$@.2
	@->_$@
	@-AWKPATH="$(srcdir)"/../awklib/eg/lib $(AWK) -i inplace -v INPLACE_SUFFIX=.orig 'BEGIN {print "before"} {gsub(/foo/, "bar"); print} END {print "after"}' _$@.1 - _$@.2 < "$(srcdir)"/inplace.in >>_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"
	@-$(CMP) "$(srcdir)"/$@.1.ok _$@.1 && rm -f _$@.1
	@-$(CMP) "$(srcdir)"/$@.1.orig.ok _$@.1.orig && rm -f _$@.1.orig
	@-$(CMP) "$(srcdir)"/$@.2.ok _$@.2 && rm -f _$@.2
	@-$(CMP) "$(srcdir)"/$@.2.orig.ok _$@.2.orig && rm -f _$@.2.orig

inplace3::
	@echo $@; $(CHCP) $(ORIGCP)
	@-cp "$(srcdir)"/inplace.1.in _$@.1
	@-cp "$(srcdir)"/inplace.2.in _$@.2
	@->_$@
	@-AWKPATH="$(srcdir)"/../awklib/eg/lib $(AWK) -i inplace -v inplace::suffix=.bak 'BEGIN {print "before"} {gsub(/foo/, "bar"); print} END {print "after"}' _$@.1 - _$@.2 < "$(srcdir)"/inplace.in >>_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-AWKPATH="$(srcdir)"/../awklib/eg/lib $(AWK) -i inplace -v inplace::suffix=.bak 'BEGIN {print "Before"} {gsub(/bar/, "foo"); print} END {print "After"}' _$@.1 - _$@.2 < "$(srcdir)"/inplace.in >>_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"
	@-$(CMP) "$(srcdir)"/$@.1.ok _$@.1 && rm -f _$@.1
	@-$(CMP) "$(srcdir)"/$@.1.bak.ok _$@.1.bak && rm -f _$@.1.bak
	@-$(CMP) "$(srcdir)"/$@.2.ok _$@.2 && rm -f _$@.2
	@-$(CMP) "$(srcdir)"/$@.2.bak.ok _$@.2.bak && rm -f _$@.2.bak

inplace3bcomp::
	@echo $@; $(CHCP) $(ORIGCP)
	@-cp "$(srcdir)"/inplace.1.in _$@.1
	@-cp "$(srcdir)"/inplace.2.in _$@.2
	@->_$@
	@-AWKPATH="$(srcdir)"/../awklib/eg/lib $(AWK) -i inplace -v INPLACE_SUFFIX=.orig 'BEGIN {print "before"} {gsub(/foo/, "bar"); print} END {print "after"}' _$@.1 - _$@.2 < "$(srcdir)"/inplace.in >>_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-AWKPATH="$(srcdir)"/../awklib/eg/lib $(AWK) -i inplace -v INPLACE_SUFFIX=.orig 'BEGIN {print "Before"} {gsub(/bar/, "foo"); print} END {print "After"}' _$@.1 - _$@.2 < "$(srcdir)"/inplace.in >>_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"
	@-$(CMP) "$(srcdir)"/$@.1.ok _$@.1 && rm -f _$@.1
	@-$(CMP) "$(srcdir)"/$@.1.orig.ok _$@.1.orig && rm -f _$@.1.orig
	@-$(CMP) "$(srcdir)"/$@.2.ok _$@.2 && rm -f _$@.2
	@-$(CMP) "$(srcdir)"/$@.2.orig.ok _$@.2.orig && rm -f _$@.2.orig

testext::
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) ' /^(@load|BEGIN|function)/,/^}/' "$(top_srcdir)"/extension/testext.c > testext.awk
	@-$(AWK) -f ./testext.awk >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)" && rm -f _$@ testext.awk testexttmp.txt

getfile:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -v TESTEXT_QUIET=1 -ltestext -f $@.awk < $(srcdir)/$@.awk >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

readdir:
	@echo $@; $(CHCP) $(ORIGCP)
	@-if [ "`uname`" = Linux ] && [ "`stat -f . 2>/dev/null | awk 'NR == 2 { print $$NF }'`" = nfs ];  then \
	echo This test may fail on GNU/Linux systems when run on NFS or JFS filesystems.; \
	echo If it does, try rerunning on an ext'[234]' filesystem. ; \
	fi
	@-$(AWK) -f "$(srcdir)"/readdir.awk "$(top_srcdir)" | sort -n > _$@ || echo EXIT CODE: $$? >> _$@
	@-$(LS) -afi "$(top_srcdir)" > _dirlist
	@-$(LS) -lna "$(top_srcdir)" | sed 1d > _longlist
	@-$(AWK) -f "$(srcdir)"/readdir0.awk -v extout=_$@  \
		-v dirlist=_dirlist -v longlist=_longlist | sort -n  > $@.ok
	@-rm -f _dirlist _longlist
	@-$(CMP) $@.ok _$@ && rm -f $@.ok _$@

readdir_test:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -lreaddir -F$(SLASH) '{printf "[%s] [%s] [%s] [%s]\n", $$1, $$2, $$3, $$4}' "$(top_srcdir)" > $@.ok
	@-$(AWK) -lreaddir 'BEGIN { PROCINFO["readdir_override"] = 1} ; {printf "[%s] [%s] [%s] [%s]\n", $$1, $$2, $$3, $$4}' "$(top_srcdir)" > _$@
	@-$(CMP) $@.ok _$@ && rm -f $@.ok _$@

readdir_retest:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -lreaddir -F$(SLASH) -f "$(srcdir)"/$@.awk "$(top_srcdir)" > _$@
	@-if $(AWK) -f "$(srcdir)"/check_retest.awk _$@ ; \
	then \
		rm -f _$@ ; \
	else \
		echo EXIT CODE: $$? >> _$@ ; \
	fi

readall:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -lrwarray -f $@1.awk -v "ofile=readall.state" > _$@ 2>&1
	@-AWKPATH="$(srcdir)" $(AWK) -lrwarray -f $@2.awk -v "ifile=readall.state" >> _$@ 2>&1
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"
	@-$(RM) -f readall.state

fts:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-case `uname` in \
	IRIX) \
	echo This test may fail on IRIX systems when run on an NFS filesystem.; \
	echo If it does, try rerunning on an xfs filesystem. ;; \
	CYGWIN* | MSYS*) \
	echo This test may fail on CYGWIN systems when run on an NFS filesystem.; \
	echo If it does, try rerunning on an ntfs filesystem. ;; \
	esac
	@-$(AWK) -f "$(srcdir)"/fts.awk || echo EXIT CODE: $$? >> _$@
	@-$(CMP) $@.ok _$@ && rm -f $@.ok _$@

# BINMODE=2 is needed for PC tests.
charasbytes:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -b -v BINMODE=2 -f $@.awk "$(srcdir)"/$@.in | \
	od -c -t x1 | tr '	' ' ' | sed -e 's/  */ /g' -e 's/ *$$//' >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk > _$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab8:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -d__$@ -f "$(srcdir)"/$@.awk "$(srcdir)"/$@.in >_$@
	@-grep -v '^ENVIRON' __$@ | grep -v '^PROCINFO' | grep -v '^FILENAME' >> _$@ ; rm __$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab9:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/$@.awk >_$@ || echo EXIT CODE: $$? >> _$@
	@-rm -f testit.txt
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

reginttrad:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) --traditional -f "$(srcdir)"/$@.awk > _$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

colonwarn:
	@echo $@; $(CHCP) $(ORIGCP)
	@-for i in 1 2 3 4 5 ; \
	do AWKPATH="$(srcdir)" $(AWK) -f $@.awk $$i < "$(srcdir)"/$@.in 2>&1 ; \
	done > _$@ || echo EXIT CODE: $$? >> _$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dbugeval::
	@echo $@; $(CHCP) $(ORIGCP)
	@-if [ -t 0 ]; then \
	$(AWK) --debug -f /dev/null < "$(srcdir)"/$@.in > _$@  2>&1 || echo EXIT CODE: $$? >>_$@ ; \
	$(srcdir)/checkmany.sh "$@" "$(srcdir)" ; \
	fi

filefuncs:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk -v builddir="$(abs_top_builddir)"  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

genpot:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk --gen-pot >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

negtime::
	@echo $@; $(CHCP) $(ORIGCP)
	@-TZ=GMT AWKPATH="$(srcdir)" $(AWK) -f $@.awk >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-AWKPATH="$(srcdir)" $(AWK) -f checknegtime.awk "$(srcdir)"/$@.ok _$@ && rm -f _$@

watchpoint1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -D -f $@.awk $(srcdir)/$@.in < $(srcdir)/$@.script >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

pty1:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-case `uname` in \
	*[Oo][Ss]/390*) : ;; \
	*) AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@ ; \
	$(srcdir)/checkmany.sh "$@" "$(srcdir)" ;; \
	esac

pty2:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-case `uname` in \
	*[Oo][Ss]/390*) : ;; \
	*) AWKPATH="$(srcdir)" $(AWK) -f $@.awk | od -c | $(AWK) '{ $$1 = $$1 ; print }' >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@ ; \
	$(srcdir)/checkmany.sh "$@" "$(srcdir)" ;; \
	esac

sourcesplit:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --source='BEGIN { a = 5;' --source='print a }' >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

eofsrc1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@a.awk -f $@b.awk >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsbad_cmd:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -v foo:bar=3 -v foo:::blat=4 1 /dev/null >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

# Use [:] in the regexp to keep MSYS from converting the /'s to \'s.
nonfatal1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk 2>&1 | $(AWK) '{print gensub(/invalid[:].*$$/, "invalid", 1, $$0)}' >_$@ || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

longwrds:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk -v SORT="$(SORT)" < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsidentifier:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk -v SORT="$(SORT2)" >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

spacere:
	@echo $@; $(CHCP) $(ORIGCP)
	@-LC_ALL=C AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typedregex4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -v x=@$(SLASH)foo/ -f "$(srcdir)"/$@.awk y=@$(SLASH)bar/ /dev/null >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

iolint:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@echo hello > 'echo hello'
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"
	@-$(RM) -f cat 'echo hello' f1 f2 cksum

argcasfile:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(AWK) -f "$(srcdir)"/$@.awk ARGC=1 ' /no/such/file' < "$(srcdir)/$@.in" >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectbuiltin2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-for test in 0 1 2 3 4 5 ; do \
	AWKPATH="$(srcdir)" $(AWK) -v test=$$test -f $@.awk ; \
	done > _$@ 2>&1 || exit 0
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nlstringtest:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=FRA_FRA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk "$(srcdir)" >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dbugbadcmd:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --debug="$(srcdir)/$@-in.txt" -f $@.awk < "$(srcdir)/$@.in" >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dbugbreak:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) --debug="$(srcdir)/$@-in.txt" -f $@.awk < "$(srcdir)/$@.in" >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"
Gt-dummy:
# file Maketests, generated from Makefile.am by the Gentests program
addcomma:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

anchgsub:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

anchor:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arrayind1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arrayind2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arrayind3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arrayparm:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arrayprm2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arrayprm3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arrayref:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arrymem1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arryref2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arryref3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arryref4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arryref5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arynasty:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aryprm1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aryprm2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aryprm3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aryprm4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aryprm5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aryprm6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aryprm7:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aryprm8:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aryprm9:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arysubnm:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aryunasgn:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

asgext:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

assignnumfield:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

assignnumfield2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

assignnumfield3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-CMP="$(TESTOUTCMP)" $(srcdir)/checkmany.sh "$@" "$(srcdir)"

back89:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

backgsub:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

badassign1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

badbuild:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

badbyte:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

badbreak:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

callparam:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

case-check:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

childin:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

close_status:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

closebad:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

clsflnam:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

cmdlinefsbacknl:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(LOCALES) AWK="$(AWKPROG) $(GAWK_TEST_ARGS)" "$(srcdir)"/$@.sh  > _$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

cmdlinefsbacknl2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(LOCALES) AWK="$(AWKPROG) $(GAWK_TEST_ARGS)" "$(srcdir)"/$@.sh  > _$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

compare2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

concat1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

concat2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

concat3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

concat4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

concat5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

convfmt:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

datanonl:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

defref:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

delargv:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

delarpm2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

delarprm:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

delfunc:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dfacheck2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dfamb1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dfastress:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

divzero:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

divzero2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dynlj:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

elemnew5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

elemnew6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

eofsplit:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

escapebrace:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --posix < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

exit2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

exitval2:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

exitval3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fcall_exit:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fcall_exit2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fieldassign:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fieldindex:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fldchg:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fldchgnf:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fldterm:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fmtmix:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-CMP="$(TESTOUTCMP)" $(srcdir)/checkmany.sh "$@" "$(srcdir)"

fnamedat:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fnarray:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fnarray2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fnaryscl:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fnasgnm:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fnmisc:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fordel:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

forref:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

forsimp:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fsbs:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fscaret:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fsonemb:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fsnul1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fsrs:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fstabplus:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

funsemnl:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

funsmnam:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

funstack:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

getline:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

getline3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

getline4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

getline5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

getlnfa:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

getnr2tb:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

getnr2tm:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

greek-equiv:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

greek-utf:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gsubasgn:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gsubnulli18n:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gsubtest:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gsubtst2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gsubtst3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gsubtst4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gsubtst5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gsubtst6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=C; export GAWKLOCALE; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gsubtst7:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gsubtst8:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gsubtst9:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

hex:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

hex2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

hex3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

hsprint:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-CMP="$(TESTOUTCMP)" $(srcdir)/checkmany.sh "$@" "$(srcdir)"

inpref:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

inputred:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

intest:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

intprec:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

iobug1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

inf-nan-str:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

leaddig:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

leadnl:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

litoct:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --traditional < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

longsub:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

manglprm:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

match4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

match5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

matchbadarg1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

matchbadarg2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

matchuninitialized:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

math:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

membug1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

memleak:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

memleak4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

minusstr:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mmap8k:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nasty:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nasty2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

negexp:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

negrange:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nested:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nfldstr:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nfloop:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nfneg:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nfset:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nlfldsep:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

negexp2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nlinstr:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nlstrina:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

noeffect:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nofmtch:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

noloop1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

noloop2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nonl:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

noparms:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nulinsrc:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nulrsend:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

numindex:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

numrange:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

numstr1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

numsubstr:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

octsub:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ofmt:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ofmta:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ofmtbig:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ofmtfidl:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ofmts:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ofmtstrnum:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ofs1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

onlynl:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

opasnidx:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

opasnslf:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

paramasfunc1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --posix >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

paramasfunc2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --posix >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

paramdup:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

paramres:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

paramtyp:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

paramuninitglobal:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

paramtyp2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

parse1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

parsefld:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

parseme:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

pcntplus:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

posix-inf:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --posix >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

posix2008sub:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --posix >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

posix_compare:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --posix >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

prdupval:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

prec:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

printf-corners:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-CMP="$(TESTOUTCMP)" $(srcdir)/checkmany.sh "$@" "$(srcdir)"

printf0:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --posix >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

printf1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

printfchar:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

prmarscl:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

prmreuse:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

prt1eval:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

prtoeval:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rand:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

randtest:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(LOCALES) AWK="$(AWKPROG) $(GAWK_TEST_ARGS)" "$(srcdir)"/$@.sh  > _$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

range1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

range2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=C; export GAWKLOCALE; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

readbuf:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rebrackloc:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rebt8b1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rebuild:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regeq:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regex3minus:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regexpbad:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regexpbrack:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regexpbrack2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regexpbrack3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regexprange:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regexpuparrow:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regrange:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

reindops:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

reparse:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

resplit:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rri1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rs:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rscompat:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --posix < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rsnul1nl:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rsnullre:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rsnulw:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rstest1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rstest2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rstest3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rstest4:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rstest5:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rswhite:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

scalar:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

sclforin:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

sclifin:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

setrec0:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

setrec1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

shortest-match:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

sigpipe1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

sortempty:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

sortglos:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

splitany:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

splitargv:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

splitarr:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

splitdef:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

splitvar:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

splitwht:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

splitwht2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

status-close:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

strcat1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

strfieldnum:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

strnum1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

strnum2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

strsubscript:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

strtod:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

subamp:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

subback:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

subi18n:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

subsepnm:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

subslash:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

substr:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

swaplns:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

synerr1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

synerr2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

synerr3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

tailrecurse:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

tradanch:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --traditional < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

trailbs:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

uninit2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

uninit3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

uninit4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

uninit5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

uninitialized:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

unterm:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

uparrfs:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

uplus:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

uplus2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

wideidx:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

wideidx2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

widesub:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

widesub2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

widesub3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

widesub4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

wjposer1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

zero2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

zeroe0:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

zeroflag:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fflush:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(LOCALES) AWK="$(AWKPROG) $(GAWK_TEST_ARGS)" "$(srcdir)"/$@.sh  > _$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

getlnhd:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

localenl:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(LOCALES) AWK="$(AWKPROG) $(GAWK_TEST_ARGS)" "$(srcdir)"/$@.sh  > _$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rtlen:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(LOCALES) AWK="$(AWKPROG) $(GAWK_TEST_ARGS)" "$(srcdir)"/$@.sh  > _$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rtlen01:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(LOCALES) AWK="$(AWKPROG) $(GAWK_TEST_ARGS)" "$(srcdir)"/$@.sh  > _$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aadelete1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aadelete2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aarray1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aasort:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

aasorti:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ar2fn_elnew_sc:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ar2fn_elnew_sc2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ar2fn_fmod:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ar2fn_unxptyp_aref:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ar2fn_unxptyp_val:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arraysort:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arraysort2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

arraytype:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

asortbool:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

asortsymtab:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

backw:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

clos1way:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=C; export GAWKLOCALE; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

clos1way2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

clos1way3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

clos1way4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

clos1way5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

clos1way6:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

crlf:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

csv1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --csv < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

csv2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --csv >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

csv3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --csv < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

csvodd:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --csv < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

csv4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --csv < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dbugarray1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --debug < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dbugarray2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --debug < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dbugarray3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --debug < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dbugarray4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --debug < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dbugeval2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --debug < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dbugeval3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --debug < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dbugeval4:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --debug < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dbugtypedre1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --debug < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dbugtypedre2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --debug < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

delmessy:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

delsub:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

dfacheck1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

elemnew1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

elemnew2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

elemnew3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

elemnew4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

equiv:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

exit:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(LOCALES) AWK="$(AWKPROG) $(GAWK_TEST_ARGS)" "$(srcdir)"/$@.sh  > _$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-CMP="$(TESTOUTCMP)" $(srcdir)/checkmany.sh "$@" "$(srcdir)"

elemnew7:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fieldwdth:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

forcenum:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --non-decimal-data >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fpat1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fpat2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fpat3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fpat4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fpat5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fpat6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fpat7:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fpat8:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fpat9:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fpatnull:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fsfwfs:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

functab1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

functab2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

functab3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

functab6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

funlen:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fwtest:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fwtest2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fwtest3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fwtest4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fwtest5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fwtest6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fwtest7:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fwtest8:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gensub:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gensub2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gensub3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gensub4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gensub5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

getlndir:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gnuops2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gnuops3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gnureops:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

gsubind:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

hexfloat:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-CMP="$(TESTOUTCMP)" $(srcdir)/checkmany.sh "$@" "$(srcdir)"

icasefs:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

icasers:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

id:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

igncdym:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

igncfs:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ignrcas2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ignrcas4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ignrcase:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

include:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectbuiltin:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectbuiltin3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectbuiltin4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectbuiltin5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectbuiltin6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectcall:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectcall2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectbuiltin7:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectbuiltin8:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectbuiltin9:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectbuiltin10:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

indirectcall3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

intarray:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --non-decimal-data >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

isarrayunset:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lint:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lintexp:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lintindex:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lintint:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lintlength:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lintplus:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lintplus2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lintplus3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lintindexarr:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lintset:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lintsubarray:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

linttypeof:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lintwarn:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

match1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

match2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

match3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mdim1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mdim2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mdim3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mdim4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mdim5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mdim6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mdim7:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mdim8:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mdim9:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

memleak2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

memleak3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mktime:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

modifiers:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(LOCALES) AWK="$(AWKPROG) $(GAWK_TEST_ARGS)" "$(srcdir)"/$@.sh  > _$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

muldimposix:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --posix >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nastyparm:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

next:
	@echo $@; $(CHCP) $(ORIGCP)
	@-$(LOCALES) AWK="$(AWKPROG) $(GAWK_TEST_ARGS)" "$(srcdir)"/$@.sh  > _$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nondec:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nondec2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --non-decimal-data >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nonfatal2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nonfatal3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsbad:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsbad2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsbad3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsforloop:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsfuncrecurse:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsindirect1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsindirect2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsprof1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsprof2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsprof3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

octdec:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

patsplit:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsub:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

posix:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-CMP="$(TESTOUTCMP)" $(srcdir)/checkmany.sh "$@" "$(srcdir)"

printfbad1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

printfbad3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

printfbad4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

printhuge:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

procinfs:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile8:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile9:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile10:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile11:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile13:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile14:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile15:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile16:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

profile17:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --pretty-print=_$@ >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

re_test:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regexsub:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regnul1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regnul2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regx8bit:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

reint:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

regexnest:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

reint2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rsgetline:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rsstart1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rsstart2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rstest6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

sandbox1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --sandbox >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

shadow:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

shadowbuiltin:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

sortfor:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

sortfor2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

sortu:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

split_after_fpat:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

splitarg4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

strftfld:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

strtonum:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

strtonum1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

stupid1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

stupid2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

stupid3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

stupid4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

stupid5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

switch2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab7:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab10:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab11:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab12:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

symtab13:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

switch3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

strftime2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

timeout:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typedregex1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typedregex2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typedregex3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typedregex5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typedregex6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typeof1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typeof2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typeof3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typeof4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typeof5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typeof6:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typeof7:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typeof8:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

typeof9:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

unicode1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

double1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

double2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-CMP="$(TESTOUTCMP)" $(srcdir)/checkmany.sh "$@" "$(srcdir)"

inf-nan-torture:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

intformat:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

asort:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

asorti:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

backbigs1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

backsmalls1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

backsmalls2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

commas:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fmttest:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-CMP="$(TESTOUTCMP)" $(srcdir)/checkmany.sh "$@" "$(srcdir)"

fnarydel:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

commas2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fnparydl:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

greek-8bit:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ELL_GRC; export GAWKLOCALE; $(CHCP) 1253; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

lc_num1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mbfw1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mbprintf1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mbprintf2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=JPN_JPN; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mbprintf3:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mbprintf4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mbprintf5:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mbstr1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mbstr2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mtchi18n:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=RUS_RUS; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mtchi18n2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rebt8b2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

sort1:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

sprintfc:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

apiterm:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fnmatch:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fork:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

fork2:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

functab4:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

functab5:
	@echo $@; $(CHCP) $(ORIGCP)
	@echo Expect $@ to fail with MinGW.
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

ordchr:
	@echo $@; $(CHCP) $(ORIGCP)
	@-[ -z "$$GAWKLOCALE" ] && GAWKLOCALE=ENU_USA; export GAWKLOCALE; $(CHCP) 65001; \
	AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

revout:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

revtwoway:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

rwarray:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

nsextlint:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  --lint >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

time:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrbigint:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrbigint2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M --non-decimal-data < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrcase:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrcase2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrfield:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrnegzero:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrnegzero2:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrnonum:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrnr:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M < "$(srcdir)"/$@.in >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrrem:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrrndeval:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpfrstrtonum:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

mpgforcenum:
	@echo $@; $(CHCP) $(ORIGCP)
	@-AWKPATH="$(srcdir)" $(AWK) -f $@.awk  -M >_$@ 2>&1 || echo EXIT CODE: $$? >>_$@
	@-$(srcdir)/checkmany.sh "$@" "$(srcdir)"

# end of file Maketests

# Targets generated for other tests:

Maketests: $(srcdir)/Makefile.am $(srcdir)/Gentests
	files=`cd "$(srcdir)" && echo *.awk *.in *.sh`; \
	$(AWK) -f "$(srcdir)"/Gentests "$(srcdir)"/Makefile.am $$files > $@

clean-local:
	rm -fr _* core core.* fmtspcl.ok junk strftime.ok test1 test2 \
	seq *~ readfile.ok fork.tmp.* testext.awk fts.ok readdir.ok \
	readdir_test.ok readdir_retest.ok profile1.ok X_* makepmafile

# An attempt to print something that can be grepped for in build logs
pass-fail:
	@-COUNT=`ls _* 2>/dev/null | wc -l` ; \
	if test $$COUNT = 0 ; \
	then	echo ALL TESTS PASSED ; \
	else	echo $$COUNT TESTS FAILED ; exit 1; \
	fi

# This target for my convenience to look at all the results
# Don't use POSIX or bash-isms so that it'll work on !@#$%^&*() Solaris.
diffout:
	for i in _* ; \
	do  \
		if [ "$$i" != "_*" ]; then \
		echo ============== $$i ============= ; \
		base=`echo $$i | sed 's/^_//'` ; \
		if echo "$$GAWK_TEST_ARGS" | egrep -s -e '-M|--bignum' > /dev/null && [ -r $${base}.ok-mpfr ]; then \
		diff -u $${base}.ok-mpfr $$i ; \
		elif echo "$$GAWK_TEST_ARGS" | egrep -s -e '-M|--bignum' > /dev/null && [ -r "$(srcdir)"/$${base}.ok-mpfr ]; then \
		diff -u "$(srcdir)"/$${base}.ok-mpfr $$i ; \
		elif [ -r $${base}.ok ]; then \
		diff -u $${base}.ok $$i ; \
		else \
		diff -u "$(srcdir)"/$${base}.ok  $$i ; \
		fi ; \
		fi ; \
	done | $${PAGER:-more}

# convenient way to scan valgrind results for errors
valgrind-scan:
	@echo "Scanning valgrind log files for problems:"
	@-$(AWK) -f "$(srcdir)"/valgrind.awk log.[0-9]*

# This target is for testing with electric fence.
efence:
	for i in $$(ls _* | sed 's;_\(.*\);\1;') ; \
	do \
		bad=$$(wc -l < _$$i) \
		ok=$$(wc -l < $$i.ok) ; \
		if (( $$bad == $$ok + 2 )) ; \
		then \
			rm _$$i ; \
		fi ; \
	done

# Tell versions [3.59,3.63) of GNU make to not export all variables.
# Otherwise a system limit (for SysV at least) may be exceeded.
.NOEXPORT:
