#set page(paper: "a4", numbering: "1")
#set document(title: "Correction du Devoir Surveillé n°2")
#set heading(numbering: "I.1)")
#import "../../../utils.typtp": *
#import "@preview/diagraph:0.3.6": *

#align(center, text(17pt)[
    *Option Informatique MP, DS n°2*
])

Le sujet comporte trois parties. La partie I est extraite (avec quelques modifications) du sujet CCINP 2012 (option informatique MP) ; les parties II et III sont extraites du sujet Mines-Ponts 2018 (option informatique MP). Les parties II et III ne dépendent pas de la partie I.

*Préliminaire concernant la programmation*

Il faudra coder des fonctions à l'aide du langage de programmation OCaml, tout autre langage étant exclu. Lorsque le candidat écrira une fonction, il pourra faire appel à d'autres fonctions définies dans les questions précédentes ; il pourra aussi définir des fonctions auxiliaires. Quand l'énoncé demande de coder une fonction, il n'est pas nécessaire de justifier que celle-ci est correcte, sauf si l'énoncé le demande explicitement. Enfin, si les paramètres d'une fonction à coder sont supposés vérifier certaines hypothèses, il ne sera pas utile dans l'écriture de cette fonction de tester si les hypothèses sont bien vérifiées.

Dans les questions du problème, un même identificateur écrit dans deux polices de caractères différentes désignera la même entité, mais du point de vue mathématique pour la police en italique (par exemple $n$) et du point de vue informatique pour celle en romain avec espacement fixe (par exemple `n`).

= Composition d'automates

Dans cette partie, on étudie une opération de composition de deux automates. On se limite aux automates finis déterministes complets.

Un _automate fini déterministe complet_ (ou _AFDC_) sur un alphabet $Sigma$ est un quintuplet $cal(A) = (Q, Sigma, i, T, delta)$ composé :
- d'un ensemble fini d'états $Q$ ;
- d'un état initial $i in Q$ ;
- d'un ensemble d'états terminaux $T subset.eq Q$ ;
- d'une fonction de transition $delta : Q times Sigma -> Q$, *totale* (c'est-à-dire définie pour tout couple $(q, alpha) in Q times Sigma$).

On note $epsilon$ le mot vide et $Sigma^*$ l'ensemble des mots sur $Sigma$. On étend $delta$ en une fonction $delta^* : Q times Sigma^* -> Q$ définie par :
$ forall q in Q, quad delta^* (q, epsilon) = q quad "et" quad forall alpha in Sigma, forall m in Sigma^*, quad delta^* (q, alpha m) = delta^* (delta(q, alpha), m). $

Le langage reconnu par $cal(A)$ est $L(cal(A)) = {m in Sigma^* | delta^* (i, m) in T}$.

On considère les deux AFDC $E_1$ et $E_2$ suivants sur l'alphabet $Sigma = {a, b}$, d'états initiaux respectifs $A$ et $D$, et d'états terminaux respectifs ${C}$ et ${E}$ :

#figure(caption: [Les AFDC $E_1$ (à gauche) et $E_2$ (à droite)])[
    #grid(
        columns: 2,
        column-gutter: 3em,
        align: horizon,
        raw-render(
            ```dot
            digraph {
              rankdir=LR
              node [shape=circle]
              C [shape=doublecircle]
              "" [shape=none]
              "" -> A
              A -> A [label="b"]
              A -> B [label="a"]
              B -> A [label="b", constraint=false]
              B -> C [label="a"]
              C -> C [label="a, b"]
            }
            ```,
        ),
        raw-render(
            ```dot
            digraph {
              rankdir=LR
              node [shape=circle]
              E [shape=doublecircle]
              "" [shape=none]
              "" -> D
              D -> E [label="a"]
              D -> F [label="b"]
              E -> E [label="a"]
              E -> F [label="b"]
              F -> F [label="a, b"]
            }
            ```,
        ),
    )
]

#question[
    Donner, sans justification, une expression régulière (ou une description ensembliste) des langages $L(E_1)$ et $L(E_2)$.
]

#correction[
    $L(E_1) = (a + b)^* a a (a + b)^*$ : les mots contenant le facteur « _aa_ ».

    $L(E_2) = a a^*$ ($= a^+$) : les mots non vides formés uniquement de _a_.
]


Soient $cal(A)_1 = (Q_1, Sigma, i_1, T_1, delta_1)$ et $cal(A)_2 = (Q_2, Sigma, i_2, T_2, delta_2)$ deux AFDC sur le même alphabet. On définit l'automate $cal(A)_1 plus.o cal(A)_2$, appelé _composition_ de $cal(A)_1$ et $cal(A)_2$, par :
$ cal(A)_1 plus.o cal(A)_2 = (Q_1 times Q_2, Sigma, (i_1, i_2), T, delta) $
où
- $T = T_1 times (Q_2 without T_2) union (Q_1 without T_1) times T_2$ ;
- pour tout $(q_1, q_2) in Q_1 times Q_2$ et tout $alpha in Sigma$, $delta((q_1, q_2), alpha) = (delta_1 (q_1, alpha), delta_2 (q_2, alpha))$.

#question[
    Construire le graphe représentant l'automate $E_1 plus.o E_2$. On ne représentera que les états accessibles depuis l'état initial $(A, D)$.
]

#correction[
    On part de $(A, D)$ et on calcule les transitions de proche en proche. On obtient 6 états accessibles. Les états terminaux sont ceux de $T_1 times (Q_2 without T_2) union (Q_1 without T_1) times T_2$, c'est-à-dire ceux où exactement une des deux composantes est terminale : $(B, E)$ et $(C, F)$.

    #figure(caption: [L'automate $E_1 plus.o E_2$ (états accessibles)])[
        #raw-render(
            ```dot
            digraph {
              rankdir=LR
              node [shape=ellipse]
              "B,E" [shape=doublecircle]
              "C,F" [shape=doublecircle]
              "" [shape=none]
              "" -> "A,D"
              "A,D" -> "B,E" [label="a"]
              "A,D" -> "A,F" [label="b"]
              "B,E" -> "C,E" [label="a"]
              "B,E" -> "A,F" [label="b"]
              "A,F" -> "A,F" [label="b"]
              "A,F" -> "B,F" [label="a"]
              "B,F" -> "C,F" [label="a"]
              "B,F" -> "A,F" [label="b", constraint=false]
              "C,E" -> "C,E" [label="a"]
              "C,E" -> "C,F" [label="b"]
              "C,F" -> "C,F" [label="a, b"]
            }
            ```,
        )
    ]
]


#question[
    Caractériser le langage reconnu par $E_1 plus.o E_2$ par une expression régulière ou une description ensembliste.
]

#correction[
    D'après le graphe : on accepte le mot « _a_ » (état $(B, E)$), et les mots qui atteignent $(C, F)$, c'est-à-dire ceux qui contiennent le facteur « _aa_ » (composante $C$) et au moins un _b_ (composante $F$).
    $ L(E_1 plus.o E_2) = {a} union {m in Sigma^* | m "contient" a a "et au moins un" b} $
    ou, en expression régulière :
    $ a + (a+b)^* a a (a+b)^* b (a+b)^* + (a+b)^* b (a+b)^* a a (a+b)^*. $
]


#question[
    Montrer que si $cal(A)_1$ et $cal(A)_2$ sont des AFDC, alors $cal(A)_1 plus.o cal(A)_2$ est un AFDC.
]

#correction[
    $Q_1 times Q_2$ est fini (produit de deux ensembles finis), $(i_1, i_2) in Q_1 times Q_2$ et $T subset.eq Q_1 times Q_2$.

    Pour tout $(q_1, q_2)$ et tout $alpha$, $delta_1 (q_1, alpha)$ et $delta_2 (q_2, alpha)$ sont définis (et uniques) car $delta_1$ et $delta_2$ sont totales. Donc $delta((q_1, q_2), alpha)$ est défini et unique : $delta$ est une fonction totale de $(Q_1 times Q_2) times Sigma$ dans $Q_1 times Q_2$. L'automate $cal(A)_1 plus.o cal(A)_2$ est donc un AFDC.
]


#question[
    Montrer que pour tous $q_1 in Q_1$, $q_2 in Q_2$ et $m in Sigma^*$ :
    $ delta^* ((q_1, q_2), m) = (delta_1^* (q_1, m), delta_2^* (q_2, m)). $
]

#correction[
    Par récurrence sur la longueur de $m$, pour tous $q_1, q_2$ simultanément.
    - $m = epsilon$ : $delta^* ((q_1, q_2), epsilon) = (q_1, q_2) = (delta_1^* (q_1, epsilon), delta_2^* (q_2, epsilon))$.
    - $m = alpha m'$ : en notant $p_1 = delta_1 (q_1, alpha)$ et $p_2 = delta_2 (q_2, alpha)$,
    $ delta^* ((q_1, q_2), alpha m') = delta^* (delta((q_1, q_2), alpha), m') = delta^* ((p_1, p_2), m') $
    $ = (delta_1^* (p_1, m'), delta_2^* (p_2, m')) = (delta_1^* (q_1, alpha m'), delta_2^* (q_2, alpha m')), $
    où l'on a utilisé l'hypothèse de récurrence pour $m'$ (avec les états $p_1, p_2$), puis la définition de $delta_1^*$ et $delta_2^*$.
]


#question[
    Montrer que pour tout $m in Sigma^*$ :
    $ m in L(cal(A)_1 plus.o cal(A)_2) <==> (m in L(cal(A)_1) "et" m in.not L(cal(A)_2)) "ou" (m in L(cal(A)_2) "et" m in.not L(cal(A)_1)). $
]

#correction[
    Soit $m in Sigma^*$, et notons $d_1 = delta_1^* (i_1, m)$ et $d_2 = delta_2^* (i_2, m)$. D'après la question 5, $delta^* ((i_1, i_2), m) = (d_1, d_2)$. Donc :
    $ m in L(cal(A)_1 plus.o cal(A)_2) & <==> (d_1, d_2) in T_1 times (Q_2 without T_2) union (Q_1 without T_1) times T_2 \
    & <==> (d_1 in T_1 "et" d_2 in.not T_2) "ou" (d_1 in.not T_1 "et" d_2 in T_2) \
    & <==> (m in L(cal(A)_1) "et" m in.not L(cal(A)_2)) "ou" (m in.not L(cal(A)_1) "et" m in L(cal(A)_2)). $
]


#question[
    Quelle relation liant les langages reconnus par les automates $cal(A)_1$, $cal(A)_2$ et $cal(A)_1 plus.o cal(A)_2$ peut-on en déduire ?
]

#correction[
    $ L(cal(A)_1 plus.o cal(A)_2) = (L(cal(A)_1) without L(cal(A)_2)) union (L(cal(A)_2) without L(cal(A)_1)) = L(cal(A)_1) Delta L(cal(A)_2) $
    C'est la _différence symétrique_ des deux langages. En particulier, la différence symétrique de deux langages reconnaissables est reconnaissable.

    Sur l'exemple : $L(E_1) without L(E_2)$ est formé des mots contenant _aa_ qui ne sont pas de la forme $a^+$, donc qui contiennent un _b_ ; et $L(E_2) without L(E_1) = {a}$. On retrouve la question 3.
]


#question[
    Comment modifier l'ensemble $T$ des états terminaux de $cal(A)_1 plus.o cal(A)_2$ pour obtenir un automate reconnaissant $L(cal(A)_1) inter L(cal(A)_2)$ ? Et $L(cal(A)_1) union L(cal(A)_2)$ ? Et $L(cal(A)_1) without L(cal(A)_2)$ ?
]

#correction[
    On garde le même automate (mêmes états, même état initial, mêmes transitions), et on change seulement les états terminaux. Le même raisonnement qu'à la question 6 donne :
    - $T_1 times T_2$ pour $L(cal(A)_1) inter L(cal(A)_2)$ ;
    - $T_1 times Q_2 union Q_1 times T_2$ pour $L(cal(A)_1) union L(cal(A)_2)$ ;
    - $T_1 times (Q_2 without T_2)$ pour $L(cal(A)_1) without L(cal(A)_2)$.

    C'est la construction de l'_automate produit_ du cours.
]


= Recherche naïve d'un motif

Le but des parties II et III est d'étudier des algorithmes permettant de rechercher efficacement des occurrences d'une chaîne de caractères (appelée _motif_) à l'intérieur d'une longue chaîne de caractères.

*Définitions générales*

On fixe un _alphabet_ $Sigma$, c'est-à-dire un ensemble fini, dont les éléments sont appelés _symboles_. On note $lambda > 0$ le nombre d'éléments de cet alphabet, et on suppose que cette taille $lambda$ est disponible depuis les fonctions OCaml à implémenter sous la forme d'une constante globale `lambda`. Par exemple :

```ocaml
let lambda = 5
```

On supposera que les éléments de $Sigma$ sont ordonnés, par exemple par ordre alphabétique, et on les note dans l'ordre $alpha_0 < dots < alpha_(lambda-1)$. On dit que le _code_ d'un symbole $alpha$ de l'alphabet est l'entier $i$ tel que $alpha = alpha_i$ ($0 <= i <= lambda - 1$).

Une _chaîne de caractères_ $s$ est une suite finie _non vide_ $u_1 dots u_k$ de symboles de $Sigma$. La _longueur_ de $s$ est son nombre de symboles, c'est-à-dire, ici, $k$. On représentera en OCaml les chaînes de caractères par des listes d'entiers (`int list`), chaque entier étant le code d'un symbole. Ainsi, si l'alphabet est $Sigma = {a, b, c}$, dans cet ordre, la chaîne de caractères « _abac_ » sera représentée par la liste `[0; 1; 0; 2]`. En particulier, on n'utilisera jamais le type `string` d'OCaml.

Une _occurrence_ d'une chaîne de caractères $s = alpha_1 dots alpha_k$ (aussi appelée un _motif_) dans une autre chaîne de caractères $t = beta_1 dots beta_n$ est un entier naturel $y$ avec $1 <= y <= n$ tel que, pour tout entier $i$ tel que $0 <= i <= k - 1$, $alpha_(k-i) = beta_(y-i)$. En d'autres termes, l'occurrence indique la position du dernier caractère du motif $s$ au sein de la chaîne de caractères $t$ (les positions commençant à 1).

Par exemple, si $Sigma = {a, b, c, d, e}$, $s$ est le motif « _abc_ » et $t$ la chaîne de caractères « _abcabcdababcdabcdabde_ », il y a quatre occurrences de $s$ dans $t$, à savoir : 3, 6, 12 et 16.

#question[
    Soit $s, t$ deux chaînes de caractères. Est-il possible d'avoir deux occurrences $y$ et $y'$ de $s$ dans $t$ avec $y < y'$ et $y >= y' - k + 1$ ? Si oui, donner un exemple ; sinon, le prouver.
]

#correction[
    Oui : deux occurrences peuvent se chevaucher. Par exemple, avec $s = $ « _aa_ » ($k = 2$) et $t = $ « _aaa_ », les occurrences sont $y = 2$ et $y' = 3$, et on a bien $y < y'$ et $y = 2 >= y' - k + 1 = 2$.
]


#question[
    Quel est le nombre maximal d'occurrences d'un motif de longueur $k$ dans une chaîne de caractères de longueur $n >= k$ ? Prouver que cette borne est toujours respectée, et que cette borne est atteinte.
]

#correction[
    Une occurrence $y$ vérifie $y >= k$ (il faut $k$ caractères avant elle, inclus) et $y <= n$. Il y a donc au plus $n - k + 1$ occurrences, puisque deux occurrences distinctes sont des entiers distincts de $⟦k, n⟧$.

    La borne est atteinte : pour $s = a^k$ et $t = a^n$, tout $y in ⟦k, n⟧$ est une occurrence.
]


#question[
    Programmer en OCaml une fonction `longueur : 'a list -> int` qui prend en entrée une liste et qui renvoie la longueur de cette liste. Quelle est la complexité de cette fonction, en terme du nombre $n$ d'éléments de la liste ?
]

#correction[
    ```ocaml
let rec longueur l = match l with
  | [] -> 0
  | _ :: r -> 1 + longueur r
```
    Un appel récursif par élément, chacun en temps constant : complexité $O(n)$.
]


#question[
    Programmer en OCaml une fonction `prefixe : int list -> int list -> bool` prenant en entrée deux listes d'entiers `s` et `t` codant des chaînes de caractères et testant si `s` est un préfixe de `t`. Quelle est la complexité de cette fonction, en terme des longueurs $k$ et $n$ de $s$ et $t$ ?
]

#correction[
    ```ocaml
let rec prefixe s t = match s, t with
  | [], _ -> true
  | _, [] -> false
  | x :: s', y :: t' -> x = y && prefixe s' t'
```
    Chaque appel retire un élément des deux listes et s'arrête dès que l'une est vide (ou dès la première différence) : au plus $min(k, n) + 1$ appels, soit une complexité $O(min(k, n))$, donc $O(k)$.
]


#question[
    À l'aide des fonctions `longueur` et `prefixe`, programmer une fonction `recherche_naive : int list -> int list -> int list`, la plus directe possible, telle que si `s` est un motif et `t` une chaîne de caractères, `recherche_naive s t` renvoie la liste des entiers $y$ qui sont des occurrences de $s$ dans $t$, triés par ordre croissant.
]

#correction[
    $s$ a une occurrence $y$ dans $t$ si et seulement si $s$ est un préfixe du suffixe de $t$ commençant à la position $y - k + 1$. On teste donc `prefixe s` sur chaque suffixe de $t$ : si le suffixe commence à la position $i$, l'occurrence trouvée est $i + k - 1$.
    ```ocaml
let recherche_naive s t =
  let k = longueur s in
  (* i : position dans t du premier élément de l *)
  let rec aux l i = match l with
    | [] -> []
    | _ :: r ->
      if prefixe s l then (i + k - 1) :: aux r (i + 1)
      else aux r (i + 1)
  in
  aux t 1
```
    Les positions $i$ sont parcourues dans l'ordre croissant, donc la liste renvoyée est triée.

    Remarque : la signature `string -> string -> int list` donnée dans l'énoncé original est une coquille, puisque les chaînes sont codées par des `int list`.
]


#question[
    Quelle est la complexité de la fonction `recherche_naive`, en terme des longueurs $k$ et $n$ de ses deux paramètres `s` et `t` ?
]

#correction[
    Le calcul de `longueur s` coûte $O(k)$. Puis, pour chacun des $n$ suffixes de $t$, on fait un appel à `prefixe` en $O(k)$, le reste étant en $O(1)$. La complexité est donc $O(k + n k) = O(n k)$.

    Elle est atteinte, par exemple pour $s = a^(k-1) b$ et $t = a^n$ : chaque test de préfixe (pour $i <= n - k + 1$) compare $k$ caractères.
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

#correction[
    Soit $q in Q_cal(A)$ et $alpha in Sigma$. Tant que $rho^j (q) != 0$, on a $rho^(j+1)(q) = rho(rho^j (q)) < rho^j (q)$ : la suite $(rho^j (q))_(j in NN)$ est une suite d'entiers naturels strictement décroissante tant qu'elle n'a pas atteint 0. Elle atteint donc 0 en au plus $q$ étapes : $rho^q (q) = 0$.

    Comme $delta(0, alpha)$ est défini par hypothèse, l'ensemble des $j$ tels que $delta(rho^j (q), alpha)$ est défini est non vide (il contient $q$, au plus).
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

#correction[
    Pour chaque transition manquante $delta(q, alpha)$, on suit les replis jusqu'au premier état où la transition par $alpha$ est définie :
    - $delta(1, a)$ : $rho(1) = 0$ et $delta(0, a) = 1$, donc $1 -->^a 1$ ;
    - $delta(2, b)$ : $rho(2) = 0$ et $delta(0, b) = 0$, donc $2 -->^b 0$ ;
    - $delta(3, a)$ : $rho(3) = 1$, $delta(1, a)$ non défini, $rho(1) = 0$, $delta(0, a) = 1$, donc $3 -->^a 1$ ;
    - $delta(3, b)$ : $rho(3) = 1$ et $delta(1, b) = 2$, donc $3 -->^b 2$.

    #figure(caption: [AFDC équivalent à $cal(A)_1$])[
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
              1 -> 1 [label="a"]
              1 -> 2 [label="b"]
              2 -> 3 [label="a"]
              2 -> 0 [label="b", constraint=false]
              3 -> 1 [label="a", constraint=false]
              3 -> 2 [label="b", constraint=false]
            }
            ```,
        )
    ]
]


#question[
    Donner (sans justification) une description concise du langage reconnu par l'AFDR $cal(A)_1$.
]

#correction[
    $cal(A)_1$ reconnaît l'ensemble des mots qui se terminent par « _aba_ », c'est-à-dire le langage $Sigma^* a b a$ (avec $Sigma = {a, b}$).
]


#question[
    Programmer en OCaml une fonction `copie_afdr : afdr -> afdr` qui renvoie un nouvel AFDR identique à l'AFDR fourni en entrée, mais ne partageant aucune donnée avec lui. On pourra utiliser la fonction standard `Array.copy : 'a array -> 'a array` qui renvoie un nouveau tableau contenant les mêmes éléments que les éléments d'entrée et s'exécute en un temps proportionnel au nombre d'éléments du tableau d'entrée.
]

#correction[
    Il faut copier aussi chacune des lignes de `transition` : `Array.copy a.transition` ne copierait que le tableau des lignes, et les lignes seraient partagées entre les deux automates.
    ```ocaml
let copie_afdr a = {
  final = Array.copy a.final;
  transition = Array.map Array.copy a.transition;
  repli = Array.copy a.repli;
}
```
]


#question[
    En s'inspirant de la réponse aux questions 15 et 16, et en utilisant la fonction `copie_afdr`, programmer une fonction `enleve_repli : afdr -> afdr` telle que, si $cal(A)$ est un AFDR, `enleve_repli A` renvoie un AFDC reconnaissant le même langage. On souhaite que cette fonction s'exécute en temps $O(k times lambda)$, où $k$ est le nombre d'états de $cal(A)$ et $lambda$ est la taille de l'alphabet. Montrer que la fonction proposée a bien cette complexité.
]

#correction[
    On complète les transitions par ordre croissant des états : si $delta(q, alpha)$ n'est pas défini, on pose $delta'(q, alpha) = delta'(rho(q), alpha)$. Comme $rho(q) < q$, la ligne de $rho(q)$ est déjà complète au moment où l'on traite $q$, et la ligne de l'état 0 est complète dès le départ.
    ```ocaml
let enleve_repli a =
  let b = copie_afdr a in
  let k = Array.length a.final in
  for q = 1 to k - 1 do
    for x = 0 to lambda - 1 do
      if b.transition.(q).(x) = -1 then
        b.transition.(q).(x) <- b.transition.(a.repli.(q)).(x)
    done
  done;
  b
```
    *Correction* : par récurrence forte sur $q$, $delta'(q, alpha) = delta(rho^j (q), alpha)$ où $j$ est le plus petit entier tel que cette transition est définie. C'est exactement l'état $q_i$ atteint dans la définition de l'acceptation par un AFDR. Les deux automates ont donc les mêmes exécutions et les mêmes états finals : ils reconnaissent le même langage.

    *Complexité* : la copie est en $O(k + k lambda)$. Les deux boucles imbriquées font $(k - 1) lambda$ tours, chacun en $O(1)$ (accès aux tableaux). Le total est en $O(k times lambda)$.
]


#question[
    Étant donné un AFDC $cal(A)$ et un mot $u = u_1 dots u_n$ sur $Sigma$, proposer un algorithme (pas un programme OCaml) en $O(n)$ pour calculer la liste triée des entiers $i$ avec $1 <= i <= n$ tels que le préfixe $u_1 dots u_i$ de $u$ est accepté par $cal(A)$.
]

#correction[
    On lit le mot $u$ dans l'AFDC à partir de l'état initial 0, une lettre à la fois. Après la lecture de $u_i$, l'automate est dans l'état $q_i = delta^*(0, u_1 dots u_i)$ : le préfixe $u_1 dots u_i$ est accepté si et seulement si $q_i$ est final. On ajoute alors $i$ à la liste résultat.

    Chaque étape coûte $O(1)$ (une transition, un test d'appartenance à $F$ et un ajout). Le parcours se fait par $i$ croissant, donc la liste est triée. La complexité est $O(n)$.
]


#question[
    Implémenter en OCaml l'algorithme de la question précédente : programmer une fonction `occurrences : afdr -> int list -> int list` telle que, si $cal(A)$ est un AFDC et `liste` une liste d'entiers $j_1, dots, j_n$ codant des symboles $alpha_(j_1), dots, alpha_(j_n)$ de l'alphabet $Sigma$, `occurrences A liste` renvoie la liste des entiers $i$ avec $1 <= i <= n$ tels que le mot $alpha_(j_1) dots alpha_(j_i)$ est reconnu par $cal(A)$. Quelle est la complexité de cette fonction en terme de la longueur $n$ de la liste d'entiers, du nombre $k$ d'états de l'automate $cal(A)$ et de $lambda$ ?
]

#correction[
    ```ocaml
let occurrences a liste =
  (* q : état courant, i : indice de la prochaine lettre lue *)
  let rec aux q i l = match l with
    | [] -> []
    | x :: r ->
      let q' = a.transition.(q).(x) in
      if a.final.(q') then i :: aux q' (i + 1) r
      else aux q' (i + 1) r
  in
  aux 0 1 liste
```
    Un appel par élément, chacun en $O(1)$ : la complexité est $O(n)$, indépendante de $k$ et de $lambda$.
]


