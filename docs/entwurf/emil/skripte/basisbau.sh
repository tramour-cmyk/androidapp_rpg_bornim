cd /home/user/emil
./bau.sh fe1 BINDUNG_ART=feld STATUR_EIGEN=1 &
./bau.sh fe2 BINDUNG_ART=feld STATUR_EIGEN=1 &
./bau.sh alt1 BINDUNG=0 &
./bau.sh alt2 BINDUNG=0 &
wait
for s in fe1 fe2 alt1 alt2; do ./inst.sh $s; done
echo BASISBAU_FERTIG
