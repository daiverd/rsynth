#!/bin/sh
# Builds say and its two dictionaries into $1
# (default /opt/rsynth): bin/, and lib/dict/ which say looks in.
#   build-rusty-tts.sh PREFIX CMUDICT BEEP
# CMUDICT is cmudict.0.6d (aDict.db, American), BEEP is beep-1.0 (bDict.db,
# British). The automake build does not build mkdictdb or the dictionaries
# (their rules are commented out). German (deutsch.c, a compile-time choice
# in saymain.c) is not built: in this tree its rules return no phonemes.
set -e
PREFIX=${1:-/opt/rsynth}
autoreconf -fi
./configure
make PREFIX="$PREFIX" say
COMMON="opsynth.c elements.c holmes.c trie.c phtoelm.c darray.c say.c phones.c text.c english.c deutsch.c charset.c"
DEFS="-DHAVE_CONFIG_H -I. -O2"
gcc $DEFS -o mkdictdb $COMMON lang_english.c mkdictdb.c -lgdbm -lm
mkdir -p "$PREFIX/bin" "$PREFIX/lib/dict"
install -m 0755 say "$PREFIX/bin/"
LANG=en_US ./mkdictdb "$2" "$PREFIX/lib/dict/aDict.db"
LANG=en_GB ./mkdictdb "$3" "$PREFIX/lib/dict/bDict.db"
