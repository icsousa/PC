import java.util.random;

interface Jogo {
    Partida participa();
}

interface Partida {
    String adivinha(int n);
}

