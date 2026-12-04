#set page(paper: "a4", numbering: "1", margin: (x: 2cm, y: 1.8cm))
#set document(title: "Devoir Surveillé n°2")
#set heading(numbering: "I.1)")
#import "../../../utils.typtp": *
#import "@preview/diagraph:0.3.6": *

#align(center, text(17pt)[
    *Option Informatique MP, DS n°2*
])

Le sujet est le sujet Mines-Ponts 2018 (option informatique MP).

Le but du problème est d'étudier des algorithmes permettant de rechercher efficacement des occurrences d'une ou plusieurs chaînes de caractères (appelées _motifs_) à l'intérieur d'une longue chaîne de caractères.

*Préliminaire concernant la programmation*

Il faudra coder des fonctions à l'aide du langage de programmation OCaml, tout autre langage étant exclu. Lorsque le candidat écrira une fonction, il pourra faire appel à d'autres fonctions définies dans les questions précédentes ; il pourra aussi définir des fonctions auxiliaires. Quand l'énoncé demande de coder une fonction, il n'est pas nécessaire de justifier que celle-ci est correcte, sauf si l'énoncé le demande explicitement. Enfin, si les paramètres d'une fonction à coder sont supposés vérifier certaines hypothèses, il ne sera pas utile dans l'écriture de cette fonction de tester si les hypothèses sont bien vérifiées.

Dans les questions du problème, un même identificateur écrit dans deux polices de caractères différentes désignera la même entité, mais du point de vue mathématique pour la police en italique (par exemple $n$) et du point de vue informatique pour celle en romain avec espacement fixe (par exemple `n`).

*Définitions générales*

On fixe un _alphabet_ $Sigma$, c'est-à-dire un ensemble fini, dont les éléments sont appelés _symboles_. On note $lambda > 0$ le nombre d'éléments de cet alphabet, et on suppose que cette taille $lambda$ est disponible depuis les fonctions OCaml à implémenter sous la forme d'une constante globale `lambda`. Par exemple :

```ocaml
let lambda = 5
```

On supposera que les éléments de $Sigma$ sont ordonnés, par exemple par ordre alphabétique, et on les note dans l'ordre $alpha_0 < dots < alpha_(lambda-1)$. On dit que le _code_ d'un symbole $alpha$ de l'alphabet est l'entier $i$ tel que $alpha = alpha_i$ ($0 <= i <= lambda - 1$).

Une _chaîne de caractères_ $s$ est une suite finie _non vide_ $u_1 dots u_k$ de symboles de $Sigma$. La _longueur_ de $s$ est son nombre de symboles, c'est-à-dire, ici, $k$. On représentera en OCaml les chaînes de caractères par des listes d'entiers (`int list`), chaque entier étant le code d'un symbole. Ainsi, si l'alphabet est $Sigma = {a, b, c}$, dans cet ordre, la chaîne de caractères « _abac_ » sera représentée par la liste `[0; 1; 0; 2]`. En particulier, on n'utilisera jamais le type `string` d'OCaml.

= Recherche naïve d'un motif

Une _occurrence_ d'une chaîne de caractères $s = alpha_1 dots alpha_k$ (aussi appelée un _motif_) dans une autre chaîne de caractères $t = beta_1 dots beta_n$ est un entier naturel $y$ avec $1 <= y <= n$ tel que, pour tout entier $i$ tel que $0 <= i <= k - 1$, $alpha_(k-i) = beta_(y-i)$. En d'autres termes, l'occurrence indique la position du dernier caractère du motif $s$ au sein de la chaîne de caractères $t$ (les positions commençant à 1).

Par exemple, si $Sigma = {a, b, c, d, e}$, $s$ est le motif « _abc_ » et $t$ la chaîne de caractères « _abcabcdababcdabcdabde_ », il y a quatre occurrences de $s$ dans $t$, à savoir : 3, 6, 12 et 16.

#question[
    Soit $s, t$ deux chaînes de caractères. Est-il possible d'avoir deux occurrences $y$ et $y'$ de $s$ dans $t$ avec $y < y'$ et $y >= y' - k + 1$ ? Si oui, donner un exemple ; sinon, le prouver.
]

#question[
    Quel est le nombre maximal d'occurrences d'un motif de longueur $k$ dans une chaîne de caractères de longueur $n >= k$ ? Prouver que cette borne est toujours respectée, et que cette borne est atteinte.
]

#question[
    Programmer en OCaml une fonction `longueur : 'a list -> int` qui prend en entrée une liste et qui renvoie la longueur de cette liste. Quelle est la complexité de cette fonction, en terme du nombre $n$ d'éléments de la liste ?
]

#question[
    Programmer en OCaml une fonction `prefixe : int list -> int list -> bool` prenant en entrée deux listes d'entiers `s` et `t` codant des chaînes de caractères et testant si `s` est un préfixe de `t`. Quelle est la complexité de cette fonction, en terme des longueurs $k$ et $n$ de $s$ et $t$ ?
]

#question[
    À l'aide des fonctions `longueur` et `prefixe`, programmer une fonction `recherche_naive : int list -> int list -> int list`, la plus directe possible, telle que si `s` est un motif et `t` une chaîne de caractères, `recherche_naive s t` renvoie la liste des entiers $y$ qui sont des occurrences de $s$ dans $t$, triés par ordre croissant.
]

#question[
    Quelle est la complexité de la fonction `recherche_naive`, en terme des longueurs $k$ et $n$ de ses deux paramètres `s` et `t` ?
]

= Automates finis déterministes à repli

Un _automate fini déterministe à repli_ (ou _AFDR_) sur l'alphabet $Sigma$ est un quadruplet $cal(A) = (k, F, delta, rho)$ tel que :
- $k in NN$ est un entier strictement positif représentant le _nombre d'états_ de $cal(A)$ ; l'ensemble des _états_ de $cal(A)$ est $Q_cal(A) = {0, 1, dots, k-1}$ et 0 est appelé l'_état initial_.
- $F subset.eq Q_cal(A)$ est un ensemble d'états, appelés _finals_.
- $delta : Q_cal(A) times Sigma -> Q_cal(A)$ est une _fonction partielle de transition_ (c'est-à-dire une fonction dont le domaine de définition est un sous-ensemble de $Q_cal(A) times Sigma$) ; on impose que $delta(0, alpha)$ soit défini pour tout $alpha in Sigma$.
- $rho : Q_cal(A) without {0} -> Q_cal(A)$ est une application (c'est-à-dire une fonction totale), appelée _fonction de repli_, telle que pour tout $q in Q_cal(A)$ avec $q != 0$, $rho(q) < q$. On prolonge $rho$ en convenant $rho(0) = 0$.

Un AFDR est représenté en OCaml par le type enregistrement suivant :

```ocaml
type afdr = {
  final : bool array;
  transition : int array array;
  repli : int array;
}
```

où :
- `final` est un tableau de taille $k$ de booléens tel que si $q in Q_cal(A)$, `final.(q)` contient `true` si et seulement si $q in F$ ;
- `transition` est un tableau de taille $k$ de tableaux de taille $lambda$ d'entiers, tel que si $q in Q_cal(A)$ et $alpha_i in Sigma$ de code $i$, `transition.(q).(i)` contient $-1$ si $delta(q, alpha_i)$ n'est pas défini, et contient $delta(q, alpha_i)$ sinon ;
- `repli` est un tableau de taille $k$ d'entiers tel que `repli.(0)` contient 0 et `repli.(q)` pour $q in Q_cal(A) without {0}$ contient $rho(q)$.

On observe que le type `afdr` ne code pas explicitement la valeur de $k$, mais $k$ est par exemple la longueur du tableau `final`.

On dessine un AFDR de manière similaire au dessin d'un automate fini déterministe classique, en faisant figurer en pointillés une flèche indiquant les replis d'un état vers un autre. Les états finals sont figurés par un double cercle.

Considérons par exemple l'automate $cal(A)_1 = (k_1, F_1, delta_1, rho_1)$ sur l'alphabet $Sigma = {a, b}$ défini par $k_1 = 4$, $F_1 = {3}$, et les fonctions $delta_1$ et $rho_1$ suivantes :

#block(breakable: false, align(center, grid(
    columns: 2,
    gutter: 3em,
    table(
        columns: 3,
        align: center,
        stroke: none,
        table.header(table.cell(colspan: 3)[$delta_1$]),
        table.hline(),
        [$q$], [$delta_1 (q, a)$], [$delta_1 (q, b)$],
        table.hline(),
        [0], [1], [0],
        [1], [], [2],
        [2], [3], [],
        [3], [], [],
        table.hline(),
    ),
    table(
        columns: 2,
        align: center,
        stroke: none,
        table.header(table.cell(colspan: 2)[$rho_1$]),
        table.hline(),
        [$q$], [$rho_1 (q)$],
        table.hline(),
        [0], [],
        [1], [0],
        [2], [0],
        [3], [1],
        table.hline(),
    ),
)))

$cal(A)_1$ peut être dessiné comme suit :

#figure(caption: [L'AFDR $cal(A)_1$])[
    #raw-render(
        ```dot
        digraph {
          rankdir=LR
          node [shape=circle]
          3 [shape=doublecircle]
          "" [shape=none]
          "" -> 0
          0 -> 0 [label="b"]
          0 -> 1 [label="a"]
          1 -> 2 [label="b"]
          2 -> 3 [label="a"]
          1 -> 0 [style=dashed, constraint=false]
          2 -> 0 [style=dashed, constraint=false]
          3 -> 1 [style=dashed, constraint=false]
        }
        ```,
    )
]

#question[
    Soit $cal(A) = (k, F, delta, rho)$ un AFDR. Pour tout $q in Q_cal(A)$, on note $rho^j (q)$ pour $j in NN$ l'application répétée $j$ fois de la fonction $rho$ à $q$, c'est-à-dire $underbrace(rho(rho(dots(rho(q)) dots)), j "fois")$. 
    
    Par convention, pour tout état $q$, on note $rho^0(q) = q$.

    Montrer que pour tout $q in Q_cal(A)$, pour tout $alpha in Sigma$, il existe $j >= 0$ tel que $delta(rho^j (q), alpha)$ est défini.
]

On dit qu'un AFDR $cal(A) = (k, F, delta, rho)$ _accepte_ un mot $u = u_1 dots u_p in Sigma^*$ s'il existe une suite finie $q_0, q'_1, q_1, q'_2, q_2, dots, q'_(p-1), q_(p-1), q'_p, q_p$ d'états de $cal(A)$ avec :
- $q_0 = 0$ ;
- pour tout $1 <= i <= p$, $q'_i = rho^j (q_(i-1))$ avec $j >= 0$ le plus petit entier tel que $delta(rho^j (q_(i-1)), u_i)$ est défini ;
- pour tout $1 <= i <= p$, $q_i = delta(q'_i, u_i)$ ;
- $q_p in F$.

Le _langage_ accepté par un AFDR est l'ensemble des mots acceptés.
Ainsi, $cal(A)_1$ accepte le mot « _ababa_ », comme le montre la suite d'états parcourus

$ 0, 0, 1, 1, 2, 2, 3, 1, 2, 2, 3. $

On remarque qu'un AFDR dont la fonction de transition $delta$ est définie partout peut être vu comme un automate fini déterministe classique, et que cet automate fini déterministe est _complet_ (ce qui signifie précisément que sa fonction de transition est définie partout). En effet, les puissances non nulles de la fonction de repli $rho$ ne sont utilisées que si la fonction de transition n'est pas définie. On appellera un tel automate fini déterministe complet un _AFDC_.

#question[
    Construire (sans justification) un AFDC sur l'alphabet ${a, b}$ reconnaissant le même langage que $cal(A)_1$ et ayant le même nombre d'états que $cal(A)_1$.
]

#question[
    Donner (sans justification) une description concise du langage reconnu par l'AFDR $cal(A)_1$.
]

#question[
    Programmer en OCaml une fonction `copie_afdr : afdr -> afdr` qui renvoie un nouvel AFDR identique à l'AFDR fourni en entrée, mais ne partageant aucune donnée avec lui. On pourra utiliser la fonction standard `Array.copy : 'a array -> 'a array` qui renvoie un nouveau tableau contenant les mêmes éléments que les éléments d'entrée et s'exécute en un temps proportionnel au nombre d'éléments du tableau d'entrée.
]

#question[
    En s'inspirant de la réponse aux questions 7 et 8, et en utilisant la fonction `copie_afdr`, programmer une fonction `enleve_repli : afdr -> afdr` telle que, si $cal(A)$ est un AFDR, `enleve_repli A` renvoie un AFDC reconnaissant le même langage. On souhaite que cette fonction s'exécute en temps $O(k times lambda)$, où $k$ est le nombre d'états de $cal(A)$ et $lambda$ est la taille de l'alphabet. Montrer que la fonction proposée a bien cette complexité.
]

#question[
    Étant donné un AFDC $cal(A)$ et un mot $u = u_1 dots u_n$ sur $Sigma$, proposer un algorithme (pas un programme OCaml) en $O(n)$ pour calculer la liste triée des entiers $i$ avec $1 <= i <= n$ tels que le préfixe $u_1 dots u_i$ de $u$ est accepté par $cal(A)$.
]

#question[
    Implémenter en OCaml l'algorithme de la question précédente : programmer une fonction `occurrences : afdr -> int list -> int list` telle que, si $cal(A)$ est un AFDC et `liste` une liste d'entiers $j_1, dots, j_n$ codant des symboles $alpha_(j_1), dots, alpha_(j_n)$ de l'alphabet $Sigma$, `occurrences A liste` renvoie la liste des entiers $i$ avec $1 <= i <= n$ tels que le mot $alpha_(j_1) dots alpha_(j_i)$ est reconnu par $cal(A)$. Quelle est la complexité de cette fonction en terme de la longueur $n$ de la liste d'entiers, du nombre $k$ d'états de l'automate $cal(A)$ et de $lambda$ ?
]

= Automate de Knuth–Morris–Pratt

L'_automate de Knuth–Morris–Pratt_ (ou _automate KMP_) associé à un motif $s = u_1 dots u_k$ sur l'alphabet $Sigma$ est un AFDR $cal(A)_s^"KMP" = (k', F, delta, rho)$ sur $Sigma$ avec :
- $k' = k + 1$.
- $F = {k}$.
- Pour tout $1 <= i <= k$, $delta(i - 1, u_i) = i$ et, pour tout $alpha in Sigma without {u_1}$, $delta(0, alpha) = 0$ ; aucune autre transition n'est définie.
- Pour tout $1 <= i <= k$, $rho(i)$ est le plus grand entier $0 <= j < i$ tel que $u_1 dots u_j$ est un _suffixe_ de $u_1 dots u_i$.

On peut ainsi vérifier que l'automate $cal(A)_1$ de la partie précédente est l'automate KMP associé à « _aba_ » sur l'alphabet $Sigma = {a, b}$.

#question[
    Construire (sans justification) l'automate KMP associé à « _ababc_ » sur l'alphabet ${a, b, c}$.
]

#question[
    Donner (sans justification) une description concise du langage reconnu par l'AFDR $cal(A)_s^"KMP"$ pour un motif $s$ arbitraire.
]

#question[
    Montrer que si $s = u_1 dots u_k$ est un motif et $(k + 1, F, delta, rho)$ l'automate KMP associé à $s$, alors pour tout $2 <= i <= k$, si $j >= 0$ est le plus petit entier tel que $delta(rho^j (rho(i - 1)), u_i)$ est défini (qui existe d'après la question 7), alors $rho(i) = delta(rho^j (rho(i - 1)), u_i)$.
]

#question[
    En utilisant la caractérisation de la question 16, programmer une fonction `automate_kmp : int list -> afdr` qui prend en entrée une liste d'entiers `s` codant une chaîne de caractères $s$ et qui renvoie l'AFDR $cal(A)_s^"KMP"$.
]

#question[
    Pour un motif $s = u_1 dots u_k$ et pour tout $1 <= i <= k$, on note $j_i$ le plus petit entier tel que $delta(rho^(j_i) (rho(i - 1)), u_i)$ est défini, comme à la question 16. Montrer que pour tout $1 <= i <= k$, $rho(i) <= rho(i - 1) + 1 - j_i$, et en déduire que $sum_(i=1)^k j_i$ est en $O(k)$.
]

#question[
    Quelle est la complexité de la fonction `automate_kmp` en terme de la longueur $k$ du motif $s$ passé en argument et de $lambda$ ? Prouver cette affirmation.
]

#question[
    En s'appuyant sur les fonctions OCaml `automate_kmp`, `enleve_repli` et `occurrences`, programmer une fonction OCaml `recherche_kmp : int list -> int list -> int list` telle que, si $s$ est un motif de longueur $k$ et $t$ une chaîne de caractères, `recherche_kmp s t` renvoie la liste des occurrences $y$ de $s$ dans $t$, triées par ordre croissant.

    Quelle est la complexité de cette fonction en terme des longueurs $k$ et $n$ de $s$ et $t$ et de $lambda$ ? Comparer avec la complexité de la fonction `recherche_naive` obtenue en question 6.
]

= Ensemble de motifs et automates à repli arborescents

On considère maintenant l'AFDR $cal(A)_2$ suivant, sur l'alphabet $Sigma = {a, b}$ :

#figure(caption: [L'AFDR $cal(A)_2$])[
    #raw-render(
        ```dot
        digraph {
          node [shape=circle]
          3 [shape=doublecircle]
          4 [shape=doublecircle]
          5 [shape=doublecircle]
          "" [shape=none]
          "" -> 0
          0 -> 1 [label="a"]
          0 -> 2 [label="b"]
          1 -> 3 [label="a"]
          1 -> 4 [label="b"]
          2 -> 5 [label="a"]
          1 -> 0 [style=dashed, constraint=false]
          2 -> 0 [style=dashed, constraint=false]
          3 -> 1 [style=dashed, constraint=false]
          4 -> 2 [style=dashed, constraint=false]
          5 -> 1 [style=dashed, constraint=false]
        }
        ```,
    )
]

#question[
    Donner (sans justification) une description concise du langage reconnu par l'AFDR $cal(A)_2$.
]

#question[
    On considère l'alphabet $Sigma = {a, b, c}$. Construire (sans justification) un AFDR dont le langage reconnu est l'ensemble des mots dont un suffixe est « _baa_ », « _bab_ » ou « _bc_ ». _Indication_ : on cherchera un AFDR tel que si $delta(q, alpha)$ est défini et $q$ est non nul, alors $delta(q, alpha) > q$.
]

On fixe maintenant un ensemble fini $S$ de motifs. L'ensemble des _occurrences de $S$ dans une chaîne de caractères $t$_ est l'ensemble des occurrences de chacun des motifs de $S$ dans $t$.

#question[
    En utilisant la fonction `recherche_kmp`, programmer une fonction `recherche_dictionnaire_kmp : int list list -> int list -> int list` telle que, si $S$ est un ensemble fini de motifs codé comme une liste de motifs, et $t$ une chaîne de caractères, `recherche_dictionnaire_kmp S t` renvoie la liste des occurrences $y$ d'un motif $s in S$ dans $t$. On n'impose pas d'ordre particulier sur cette liste, et on autorise les doublons.

    Quelle est la complexité de cette fonction, en terme du nombre $|S|$ de motifs, de la longueur $k$ maximale d'un motif, de $lambda$ et de la longueur $n$ de $t$ ?
]

#question[
    En s'inspirant de l'automate $cal(A)_2$, de la réponse à la question 22 et de la partie 3, proposer une approche pour calculer efficacement les occurrences d'un ensemble fini $S$ de motifs dans une chaîne de caractères $t$. On ne demande ni une formalisation complète de cette approche, ni une implémentation, mais une stratégie générale et les grandes étapes nécessaires à la résolution du problème. On pourra faire l'hypothèse, pour simplifier, que l'ensemble $S$ ne contient pas deux mots qui sont préfixes l'un de l'autre.

    Quelles difficultés sont à prévoir dans l'implémentation ? Quelle complexité peut-on espérer avec une telle approche, en terme du nombre $|S|$ de motifs, de la longueur $k$ maximale d'un motif, de $lambda$ et de la longueur $n$ de $t$ ? Comparer avec la complexité obtenue en réponse à la question précédente.
]
