cd /home/user/millionieme-hiver/jeu; for f in assets/audio/*.wav.import; do sed -i 's#compress/mode=0#compress/mode=2#' $f; done
sed -i 's#edit/loop_mode=0#edit/loop_mode=2#' assets/audio/chaine_tension.wav.import
