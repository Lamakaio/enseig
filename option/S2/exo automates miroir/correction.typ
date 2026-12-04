#set page(paper: "a4", numbering: "1")
#import "@preview/diagraph:0.3.6": *
#set document(title: "Correction : préfixes et suffixes transposés")
#set heading(numbering: "I.1)")
#import "../../../utils.typtp": *

#align(center, text(17pt)[
    *Exercice d'entraînement : préfixes et suffixes transposés - Correction*
])

Cet exercice est extrait du sujet Mines-Ponts 2011 (option informatique MP).

On considère dans cet exercice des mots définis sur l'alphabet $Sigma = {a, b}$.

Le _transposé_ (ou _miroir_) d'un mot $u = u_1 dots u_n$, où les $u_i$ ($1 <= i <= n$) sont des éléments de $Sigma$, est le mot, noté $tilde(u)$, qui s'écrit $u_n dots u_1$. Ainsi, le transposé de _abbbbaba_ est _ababbbba_. Un mot $u$ est un _palindrome_ s'il est identique à son transposé : $u = tilde(u)$.

Pour un entier $k$ donné, le _préfixe_ (respectivement _suffixe_) de longueur $k$ d'un mot $u$ de longueur au moins $k$ est le mot formé des $k$ premiers (respectivement derniers) symboles de $u$. Ainsi, le préfixe de longueur 3 de _abbbbaba_ est _abb_, tandis que son suffixe de longueur 4 est _baba_.

Pour tout entier $n >= 1$, on définit le langage $L_n$ sur l'alphabet $Sigma$ de la manière suivante : $L_n$ est l'ensemble des mots de longueur supérieure ou égale à $2n$ dont le suffixe de longueur $n$ est le transposé du préfixe de longueur $n$. Ainsi, _abbbbaba_ appartient à $L_1$ (car _a_ est le transposé de _a_) et à $L_2$ (car _ba_ est le transposé de _ab_), mais _abbbbaba_ n'est pas dans $L_3$.

#question[
    Donner une expression rationnelle décrivant le langage $L_1$.
]

#correction[
    Les mots de $L_1$ sont les mots de longueur au moins 2 dont la dernière lettre est égale à la première :
    $ L_1 = a (a + b)^* a + b (a + b)^* b. $
]


#question[
    Construire un automate $cal(A)$ non déterministe reconnaissant le langage $L_2$. On impose que $cal(A)$ ait un seul état initial et un seul état final ; par ailleurs, les transitions de $cal(A)$ seront étiquetées par des éléments de $Sigma$.
]

#correction[
    L'automate lit le préfixe $x y$ (de longueur 2) en le mémorisant dans ses états, lit ensuite un milieu quelconque, puis « devine » le début du suffixe : il doit lire $y$ puis $x$. Après avoir lu $y$, il suffit de se souvenir de $x$. L'automate a 10 états : l'état initial $0$, les états $1_x$ (on a lu $x$), $2_(x y)$ (on a lu le préfixe $x y$), $3_x$ (on a lu $y$ dans le suffixe) et l'état final $f$.

    #figure(caption: [Un automate non déterministe reconnaissant $L_2$])[
        #raw-render(
            ```dot
            digraph {
              rankdir=LR
              node [shape=circle, fontsize=11]
              f [shape=doublecircle]
              "" [shape=none]
              "" -> 0
              0 -> "1a" [label="a"]
              0 -> "1b" [label="b"]
              "1a" -> "2aa" [label="a"]
              "1a" -> "2ab" [label="b"]
              "1b" -> "2ba" [label="a"]
              "1b" -> "2bb" [label="b"]
              "2aa" -> "2aa" [label="a, b"]
              "2ab" -> "2ab" [label="a, b"]
              "2ba" -> "2ba" [label="a, b"]
              "2bb" -> "2bb" [label="a, b"]
              "2aa" -> "3a" [label="a"]
              "2ab" -> "3a" [label="b"]
              "2ba" -> "3b" [label="a"]
              "2bb" -> "3b" [label="b"]
              "3a" -> f [label="a"]
              "3b" -> f [label="b"]
            }
            ```,
        )
    ]
    Un mot accepté est de la forme $x y m y x$ avec $m in Sigma^*$ : il est de longueur au moins 4, de préfixe $x y$ et de suffixe $y x = tilde(x y)$. Réciproquement, tout mot de $L_2$ s'écrit ainsi. Comme la longueur est au moins 4, le préfixe et le suffixe de longueur 2 ne se chevauchent pas.
]


#question[
    Déterminiser l'automate obtenu à la question précédente. Il n'est pas nécessaire de détailler le processus de déterminisation.
]

#correction[
    Par la construction des sous-ensembles (en ne gardant que les parties accessibles), on obtient 15 états. Après le préfixe $x y$, l'automate se décompose en 4 « blocs » de 3 états, un pour chaque préfixe $x y$. Dans le bloc $x y$, on note :
    - $p_(x y) = {2_(x y)}$ : la fin du mot lu ne permet pas de conclure ;
    - $q_(x y) = {2_(x y), 3_x}$ : la dernière lettre lue est $y$ ;
    - $r_(x y) = {2_(x y), f}$ ou ${2_(x y), 3_x, f}$ : le mot lu se termine par $y x$ (état final).

    Les transitions de chaque bloc ne dépendent que des deux dernières lettres lues.

    #figure(caption: [Automate déterminisé (états accessibles)])[
        #raw-render(
            ```dot
            digraph {
              rankdir=LR
              node [shape=circle, fontsize=10, width=0.5, fixedsize=true]
              "" [shape=none]
              "" -> 0
              0 -> "1a" [label="a"]
              0 -> "1b" [label="b"]
              "1a" -> paa [label="a"]
              "1a" -> pab [label="b"]
              "1b" -> pba [label="a"]
              "1b" -> pbb [label="b"]

              raa [shape=doublecircle]
              paa -> paa [label="b"]
              paa -> qaa [label="a"]
              qaa -> raa [label="a"]
              qaa -> paa [label="b"]
              raa -> raa [label="a"]
              raa -> paa [label="b"]

              rab [shape=doublecircle]
              pab -> pab [label="a"]
              pab -> qab [label="b"]
              qab -> qab [label="b"]
              qab -> rab [label="a"]
              rab -> pab [label="a"]
              rab -> qab [label="b"]

              rba [shape=doublecircle]
              pba -> pba [label="b"]
              pba -> qba [label="a"]
              qba -> qba [label="a"]
              qba -> rba [label="b"]
              rba -> pba [label="b"]
              rba -> qba [label="a"]

              rbb [shape=doublecircle]
              pbb -> pbb [label="a"]
              pbb -> qbb [label="b"]
              qbb -> rbb [label="b"]
              qbb -> pbb [label="a"]
              rbb -> rbb [label="b"]
              rbb -> pbb [label="a"]
            }
            ```,
        )
    ]
    Avec les notations de la question 2 : $r_(a a) = {2_(a a), 3_a, f}$, $r_(a b) = {2_(a b), f}$, $r_(b a) = {2_(b a), f}$ et $r_(b b) = {2_(b b), 3_b, f}$. Cet automate déterministe est complet, et il est minimal.
]


#question[
    En s'inspirant des questions précédentes, montrer que $L_n$ est un langage rationnel pour tout $n >= 1$.
]

#correction[
    Pour un mot $w in Sigma^n$, les mots de $w Sigma^* tilde(w)$ sont exactement les mots de longueur au moins $2n$ dont le préfixe de longueur $n$ est $w$ et dont le suffixe de longueur $n$ est $tilde(w)$. Donc
    $ L_n = union.big_(w in Sigma^n) w Sigma^* tilde(w). $
    Chaque $w Sigma^* tilde(w)$ est rationnel : il est décrit par une expression rationnelle. $L_n$ est une union finie ($2^n$ termes) de langages rationnels, donc il est rationnel.

    (On peut aussi généraliser la question 2 : un automate qui mémorise le préfixe $w$ dans ses états, boucle sur un milieu quelconque, puis lit $tilde(w)$.)
]


#question[
    Soit $n >= 1$. On considère maintenant le langage $L'_n$ formé de tous les mots de longueur strictement inférieure à $2n$, ainsi que des mots de longueur supérieure ou égale à $2n$ dont le suffixe de longueur $n$ est le transposé du préfixe de longueur $n$. Indiquer si $L'_n$ est un langage rationnel et prouver la réponse.
]

#correction[
    $L'_n = L_n union {u in Sigma^* | |u| < 2n}$. Le second langage est fini ($2^0 + 2^1 + dots + 2^(2n-1)$ mots), donc rationnel. $L'_n$ est donc rationnel, comme union de deux langages rationnels.
]


#question[
    Montrer que le langage des palindromes sur l'alphabet ${a, b}$ n'est pas rationnel.
]

#correction[
    Supposons le langage $P$ des palindromes rationnel. Il est alors reconnu par un automate déterministe complet ; notons $N$ son nombre d'états. D'après le lemme de l'étoile, il existe une longueur $N$ telle que tout mot $w in P$ de longueur au moins $N$ s'écrit $w = x y z$ avec $|x y| <= N$, $y != epsilon$ et $x y^k z in P$ pour tout $k in NN$.

    Prenons $w = a^N b a^N in P$. Comme $|x y| <= N$, on a $y = a^j$ avec $1 <= j <= N$. Alors $x y^0 z = a^(N-j) b a^N$, qui n'est pas un palindrome (le _b_ n'est pas au milieu). Contradiction : $P$ n'est pas rationnel.

    (Variante : les mots $a^k b$, pour $k in NN$, ont des résiduels $(a^k b)^(-1) P$ deux à deux distincts, car $a^k in (a^k b)^(-1) P$ mais $a^j in.not (a^k b)^(-1) P$ pour $j != k$. $P$ a donc une infinité de résiduels.)
]


#question[
    Montrer que l'intersection d'une suite infinie de langages rationnels n'est pas nécessairement un langage rationnel.
]

#correction[
    Montrons que $inter.big_(n >= 1) L'_n = P$, l'ensemble des palindromes. Comme chaque $L'_n$ est rationnel (question 5) et que $P$ ne l'est pas (question 6), cela conclut.

    - Si $u$ est un palindrome de longueur $m$ et $n >= 1$ : si $m < 2n$, alors $u in L'_n$ ; sinon, le suffixe de longueur $n$ de $u = tilde(u)$ est le transposé de son préfixe de longueur $n$, donc $u in L_n subset.eq L'_n$.
    - Réciproquement, soit $u in inter.big_(n >= 1) L'_n$ de longueur $m$. Si $m <= 1$, $u$ est un palindrome. Sinon, posons $n = floor(m\/2) >= 1$, de sorte que $2n <= m$. Comme $u in L'_n$, le suffixe de longueur $n$ de $u$ est le transposé de son préfixe de longueur $n$. Ces deux moitiés couvrent tout $u$, sauf éventuellement la lettre du milieu si $m$ est impair. Donc $u_i = u_(m+1-i)$ pour tout $i$, et $u$ est un palindrome.

    C'est pour cela que l'on a ajouté les mots courts dans $L'_n$ : $inter.big_n L_n$ est vide, car aucun mot n'a une longueur au moins $2n$ pour tout $n$.
]

