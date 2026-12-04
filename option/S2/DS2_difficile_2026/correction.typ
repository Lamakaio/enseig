#set page(paper: "a4", numbering: "1")
#set document(title: "Correction du Devoir Surveillé n°2")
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
    En s'inspirant de la réponse aux questions 7 et 8, et en utilisant la fonction `copie_afdr`, programmer une fonction `enleve_repli : afdr -> afdr` telle que, si $cal(A)$ est un AFDR, `enleve_repli A` renvoie un AFDC reconnaissant le même langage. On souhaite que cette fonction s'exécute en temps $O(k times lambda)$, où $k$ est le nombre d'états de $cal(A)$ et $lambda$ est la taille de l'alphabet. Montrer que la fonction proposée a bien cette complexité.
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

#correction[
    $k' = 6$ états, $F = {5}$. Transitions : $0 -->^a 1 -->^b 2 -->^a 3 -->^b 4 -->^c 5$, et $0 -->^b 0$, $0 -->^c 0$.

    Replis (plus long bord strict de $u_1 dots u_i$) : $rho(1) = 0$ (« _a_ »), $rho(2) = 0$ (« _ab_ »), $rho(3) = 1$ (« _aba_ »), $rho(4) = 2$ (« _abab_ »), $rho(5) = 0$ (« _ababc_ »).

    #figure(caption: [Automate KMP associé à « _ababc_ »])[
        #raw-render(
            ```dot
            digraph {
              rankdir=LR
              node [shape=circle]
              5 [shape=doublecircle]
              "" [shape=none]
              "" -> 0
              0 -> 0 [label="b, c"]
              0 -> 1 [label="a"]
              1 -> 2 [label="b"]
              2 -> 3 [label="a"]
              3 -> 4 [label="b"]
              4 -> 5 [label="c"]
              1 -> 0 [style=dashed, constraint=false]
              2 -> 0 [style=dashed, constraint=false]
              3 -> 1 [style=dashed, constraint=false]
              4 -> 2 [style=dashed, constraint=false]
              5 -> 0 [style=dashed, constraint=false]
            }
            ```,
        )
    ]
]


#question[
    Donner (sans justification) une description concise du langage reconnu par l'AFDR $cal(A)_s^"KMP"$ pour un motif $s$ arbitraire.
]

#correction[
    $cal(A)_s^"KMP"$ reconnaît l'ensemble des mots qui se terminent par $s$, c'est-à-dire $Sigma^* s$.

    Avec la question 13, les entiers $i$ tels que $u_1 dots u_i$ est accepté sont exactement les occurrences de $s$ dans $u$ : c'est le principe de l'algorithme de Knuth–Morris–Pratt.
]


#question[
    Montrer que si $s = u_1 dots u_k$ est un motif et $(k + 1, F, delta, rho)$ l'automate KMP associé à $s$, alors pour tout $2 <= i <= k$, si $j >= 0$ est le plus petit entier tel que $delta(rho^j (rho(i - 1)), u_i)$ est défini (qui existe d'après la question 7), alors $rho(i) = delta(rho^j (rho(i - 1)), u_i)$.
]

#correction[
    Appelons _bord_ d'un mot $w$ tout mot qui est à la fois un préfixe strict et un suffixe de $w$ (le mot vide est toujours un bord). Pour $1 <= i <= k$, $rho(i)$ est la longueur du plus long bord de $w_i = u_1 dots u_i$.

    *Lemme* : les longueurs des bords de $w_m$ ($m >= 1$) sont exactement $rho(m), rho^2(m), dots$ jusqu'à 0.

    _Preuve_ : soit $v$ un bord de $w_m$ avec $|v| < rho(m)$. Alors $v$ et $w_(rho(m))$ sont tous deux préfixes de $w_m$ : $v$ est préfixe strict de $w_(rho(m))$. De même, ils sont tous deux suffixes de $w_m$, donc $v$ est suffixe de $w_(rho(m))$. Ainsi $v$ est un bord de $w_(rho(m))$. Réciproquement, un bord de $w_(rho(m))$ est un bord de $w_m$. Les bords de $w_m$ sont donc $w_(rho(m))$ et les bords de $w_(rho(m))$, et une récurrence (les longueurs décroissent strictement) donne le lemme.

    *Preuve de la propriété*, pour $2 <= i <= k$ : $u_1 dots u_m$ ($m >= 1$) est un bord de $w_i$ si et seulement si $u_1 dots u_(m-1)$ est un bord de $w_(i-1)$ et $u_m = u_i$. D'après le lemme, les longueurs $b$ possibles de $u_1 dots u_(m-1)$ sont $rho(i-1) > rho^2(i-1) > dots > 0$, c'est-à-dire les $rho^j (rho(i-1))$ pour $j >= 0$.

    Or, pour un état $b < k$ :
    - si $b >= 1$, $delta(b, u_i)$ est défini si et seulement si $u_(b+1) = u_i$, et vaut alors $b + 1$ ;
    - si $b = 0$, $delta(0, u_i)$ est toujours défini, et vaut 1 si $u_1 = u_i$, et 0 sinon.

    Comme les $rho^j (rho(i-1))$ décroissent avec $j$, le plus petit $j$ tel que $delta(rho^j (rho(i-1)), u_i)$ est défini correspond au plus grand bord $b$ de $w_(i-1)$ tel que $u_(b+1) = u_i$, si un tel bord existe. Dans ce cas, la transition vaut $b + 1 = rho(i)$. Sinon, on atteint $b = 0$ avec $u_1 != u_i$, la transition vaut 0, et $w_i$ n'a aucun bord non vide : $rho(i) = 0$.

    Remarque : l'énoncé original écrit « pour tout $1 <= i <= k$ », mais la propriété est fausse pour $i = 1$. On a $rho(0) = 0$ et $delta(0, u_1) = 1$, alors que $rho(1) = 0$. D'où le « $2 <= i <= k$ ».
]


#question[
    En utilisant la caractérisation de la question 16, programmer une fonction `automate_kmp : int list -> afdr` qui prend en entrée une liste d'entiers `s` codant une chaîne de caractères $s$ et qui renvoie l'AFDR $cal(A)_s^"KMP"$.
]

#correction[
    On construit d'abord toutes les transitions « vers l'avant » et les boucles sur l'état 0, puis les replis par indice croissant, à l'aide de la question 16. Au moment du calcul de $rho(i)$, les replis des états $< i$ sont déjà connus.
    ```ocaml
let automate_kmp s =
  let u = Array.of_list s in        (* u.(i-1) contient u_i *)
  let k = Array.length u in
  let final = Array.make (k + 1) false in
  final.(k) <- true;
  let transition = Array.make_matrix (k + 1) lambda (-1) in
  for x = 0 to lambda - 1 do
    transition.(0).(x) <- 0
  done;
  for i = 1 to k do
    transition.(i - 1).(u.(i - 1)) <- i   (* écrase delta(0, u_1) = 0 *)
  done;
  let repli = Array.make (k + 1) 0 in    (* rho(0) = rho(1) = 0 *)
  for i = 2 to k do
    let q = ref repli.(i - 1) in
    while transition.(!q).(u.(i - 1)) = -1 do
      q := repli.(!q)
    done;
    repli.(i) <- transition.(!q).(u.(i - 1))
  done;
  { final; transition; repli }
```
    La boucle `while` termine d'après la question 7. Les états $q$ rencontrés vérifient $q <= rho(i-1) < i - 1$, donc les transitions consultées sont déjà correctement construites.
]


#question[
    Pour un motif $s = u_1 dots u_k$ et pour tout $1 <= i <= k$, on note $j_i$ le plus petit entier tel que $delta(rho^(j_i) (rho(i - 1)), u_i)$ est défini, comme à la question 16. Montrer que pour tout $1 <= i <= k$, $rho(i) <= rho(i - 1) + 1 - j_i$, et en déduire que $sum_(i=1)^k j_i$ est en $O(k)$.
]

#correction[
    Soit $q = rho(i-1)$. Par minimalité de $j_i$, pour tout $j < j_i$, la transition $delta(rho^j (q), u_i)$ n'est pas définie. Comme $delta(0, u_i)$ est toujours défini, on a donc $rho^j (q) != 0$ pour tout $j < j_i$. La fonction $rho$ fait strictement décroître les états non nuls, donc $rho^(j_i) (q) <= q - j_i$.

    Par ailleurs, dans l'automate KMP, toute transition définie part d'un état $p$ vers $p + 1$ (transitions $delta(i-1, u_i) = i$) ou vers 0 (boucles sur l'état 0). Toute transition définie depuis $p$ arrive donc dans un état $<= p + 1$. On en déduit
    $ rho(i) = delta(rho^(j_i) (q), u_i) <= rho^(j_i) (q) + 1 <= rho(i-1) + 1 - j_i. $
    (Pour $i = 1$ : $j_1 = 0$ et $rho(1) = 0 <= 1$, l'inégalité est encore vraie.)

    Ainsi $j_i <= rho(i-1) - rho(i) + 1$, et en sommant (somme télescopique) :
    $ sum_(i=1)^k j_i <= rho(0) - rho(k) + k <= k. $
    Donc $sum_(i=1)^k j_i = O(k)$.
]


#question[
    Quelle est la complexité de la fonction `automate_kmp` en terme de la longueur $k$ du motif $s$ passé en argument et de $lambda$ ? Prouver cette affirmation.
]

#correction[
    - Création de `final` : $O(k)$ ; création de `transition` : $O(k lambda)$ ; remplissage de la ligne 0 : $O(lambda)$ ; transitions « vers l'avant » : $O(k)$.
    - Calcul des replis : pour chaque $i$ de 2 à $k$, la boucle `while` fait exactement $j_i$ tours (on part de $rho(i-1)$ et on applique $rho$ tant que la transition n'est pas définie), chacun en $O(1)$. D'après la question 18, le total est $O(k + sum j_i) = O(k)$.

    La complexité de `automate_kmp` est donc $O(k lambda)$, dominée par la création du tableau des transitions.
]


#question[
    En s'appuyant sur les fonctions OCaml `automate_kmp`, `enleve_repli` et `occurrences`, programmer une fonction OCaml `recherche_kmp : int list -> int list -> int list` telle que, si $s$ est un motif de longueur $k$ et $t$ une chaîne de caractères, `recherche_kmp s t` renvoie la liste des occurrences $y$ de $s$ dans $t$, triées par ordre croissant.

    Quelle est la complexité de cette fonction en terme des longueurs $k$ et $n$ de $s$ et $t$ et de $lambda$ ? Comparer avec la complexité de la fonction `recherche_naive` obtenue en question 6.
]

#correction[
    ```ocaml
let recherche_kmp s t = occurrences (enleve_repli (automate_kmp s)) t
```
    Les entiers $i$ renvoyés par `occurrences` sont ceux pour lesquels $t_1 dots t_i in Sigma^* s$ (question 15), c'est-à-dire les occurrences de $s$ dans $t$, dans l'ordre croissant.

    Complexité : `automate_kmp` en $O(k lambda)$, `enleve_repli` en $O((k+1) lambda)$, `occurrences` en $O(n)$. Le total est $O(k lambda + n)$, contre $O(k n)$ pour la recherche naïve : c'est bien meilleur dès que $n$ est grand devant $lambda$ (l'alphabet étant fixé, on obtient $O(k + n)$).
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

#correction[
    $cal(A)_2$ reconnaît les mots qui se terminent par « _aa_ », « _ab_ » ou « _ba_ » : $Sigma^* (a a + a b + b a)$. De manière équivalente : les mots de longueur au moins 2 qui ne se terminent pas par « _bb_ ».

    (C'est l'automate de la question suivante pour l'ensemble de motifs ${a a, a b, b a}$ : l'état $q$ correspond à un préfixe de motif, et son repli au plus long suffixe propre de ce préfixe qui est encore un préfixe de motif.)
]


#question[
    On considère l'alphabet $Sigma = {a, b, c}$. Construire (sans justification) un AFDR dont le langage reconnu est l'ensemble des mots dont un suffixe est « _baa_ », « _bab_ » ou « _bc_ ». _Indication_ : on cherchera un AFDR tel que si $delta(q, alpha)$ est défini et $q$ est non nul, alors $delta(q, alpha) > q$.
]

#correction[
    On construit l'arbre des préfixes des motifs (états : $0 = epsilon$, $1 = b$, $2 = b a$, $3 = b a a$, $4 = b a b$, $5 = b c$), avec $F = {3, 4, 5}$. Le repli d'un état est le plus long suffixe propre de son mot qui est encore un état :
    - $rho(1) = 0$, $rho(2) = 0$ (« _a_ » n'est pas un préfixe de motif), $rho(3) = 0$ ;
    - $rho(4) = 1$ : « _b_ » est un suffixe de « _bab_ » ;
    - $rho(5) = 0$.

    #figure(caption: [AFDR reconnaissant $Sigma^* (b a a + b a b + b c)$])[
        #raw-render(
            ```dot
            digraph {
              node [shape=circle]
              3 [shape=doublecircle]
              4 [shape=doublecircle]
              5 [shape=doublecircle]
              "" [shape=none]
              "" -> 0
              0 -> 0 [label="a, c"]
              0 -> 1 [label="b"]
              1 -> 2 [label="a"]
              1 -> 5 [label="c"]
              2 -> 3 [label="a"]
              2 -> 4 [label="b"]
              1 -> 0 [style=dashed, constraint=false]
              2 -> 0 [style=dashed, constraint=false]
              3 -> 0 [style=dashed, constraint=false]
              4 -> 1 [style=dashed, constraint=false]
              5 -> 0 [style=dashed, constraint=false]
            }
            ```,
        )
    ]
]


On fixe maintenant un ensemble fini $S$ de motifs. L'ensemble des _occurrences de $S$ dans une chaîne de caractères $t$_ est l'ensemble des occurrences de chacun des motifs de $S$ dans $t$.

#question[
    En utilisant la fonction `recherche_kmp`, programmer une fonction `recherche_dictionnaire_kmp : int list list -> int list -> int list` telle que, si $S$ est un ensemble fini de motifs codé comme une liste de motifs, et $t$ une chaîne de caractères, `recherche_dictionnaire_kmp S t` renvoie la liste des occurrences $y$ d'un motif $s in S$ dans $t$. On n'impose pas d'ordre particulier sur cette liste, et on autorise les doublons.

    Quelle est la complexité de cette fonction, en terme du nombre $|S|$ de motifs, de la longueur $k$ maximale d'un motif, de $lambda$ et de la longueur $n$ de $t$ ?
]

#correction[
    ```ocaml
let rec recherche_dictionnaire_kmp ls t = match ls with
  | [] -> []
  | s :: r -> recherche_kmp s t @ recherche_dictionnaire_kmp r t
```
    Chaque appel à `recherche_kmp` coûte $O(k lambda + n)$, et la concaténation `@` est linéaire en la taille de son premier argument (au plus $n$). La complexité est donc $O(|S| (k lambda + n))$ : on relit le texte $t$ une fois par motif.
]


#question[
    En s'inspirant de l'automate $cal(A)_2$, de la réponse à la question 22 et de la partie 3, proposer une approche pour calculer efficacement les occurrences d'un ensemble fini $S$ de motifs dans une chaîne de caractères $t$. On ne demande ni une formalisation complète de cette approche, ni une implémentation, mais une stratégie générale et les grandes étapes nécessaires à la résolution du problème. On pourra faire l'hypothèse, pour simplifier, que l'ensemble $S$ ne contient pas deux mots qui sont préfixes l'un de l'autre.

    Quelles difficultés sont à prévoir dans l'implémentation ? Quelle complexité peut-on espérer avec une telle approche, en terme du nombre $|S|$ de motifs, de la longueur $k$ maximale d'un motif, de $lambda$ et de la longueur $n$ de $t$ ? Comparer avec la complexité obtenue en réponse à la question précédente.
]

#correction[
    *Stratégie* (algorithme d'Aho–Corasick) : on construit un seul AFDR « arborescent » pour tous les motifs, puis on lit $t$ une seule fois.
    + Construire l'arbre des préfixes (trie) des motifs de $S$. Les états sont les préfixes des motifs, numérotés dans l'ordre d'un parcours en largeur (par longueur croissante). Les transitions vont d'un préfixe $w$ à $w alpha$, et on ajoute $delta(0, alpha) = 0$ pour les $alpha$ qui ne commencent aucun motif. Les états finals sont les motifs.
    + Calculer les replis : $rho(w)$ est l'état correspondant au plus long suffixe propre de $w$ qui est un préfixe d'un motif. Comme à la question 16, si $w = v alpha$, on a $rho(w) = delta(rho^j (rho(v)), alpha)$ pour le plus petit $j$ tel que cette transition est définie. On calcule ces replis dans l'ordre du parcours en largeur, car $rho(v)$ est plus court que $w$.
    + Rendre finals les états dont un suffixe est un motif : $q$ est final si $rho(q)$ l'est (propagation dans l'ordre du parcours en largeur). Par exemple, pour $S = {b, a b c}$, l'état « _ab_ » doit être final.
    + Supprimer les replis avec `enleve_repli` (valide car $rho(q) < q$ grâce à la numérotation), puis appeler `occurrences` sur $t$.

    *Difficultés* : la construction du trie et la numérotation des états en largeur (il faut une file), le calcul des replis dans le bon ordre, la propagation des états finals. Si l'on veut savoir _quel_ motif apparaît, il faut aussi mémoriser, pour chaque état, la liste des motifs qui en sont suffixes.

    *Complexité* : le trie a au plus $|S| k + 1$ états. La construction des transitions coûte $O(|S| k lambda)$. Le calcul des replis est en $O(|S| k)$ par un argument amorti analogue à la question 18, appliqué le long de chaque branche. La suppression des replis coûte $O(|S| k lambda)$ et la lecture de $t$ coûte $O(n)$. Au total, $O(|S| k lambda + n)$, contre $O(|S| (k lambda + n))$ à la question précédente : le texte n'est lu qu'une seule fois.
]

