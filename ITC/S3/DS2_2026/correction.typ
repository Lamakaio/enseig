#set page(paper: "a4", numbering: "1")
#set document(title: "Devoir Surveillé n°2 - Correction")
#set heading(numbering: "I.1)")
#import "../../../utils.typtp": *

// Numérotation des lignes pour les codes à compléter
#let numerote(body) = {
    show raw.line: l => box(width: 1.5em, align(right, text(fill: luma(50%), str(l.number)))) + h(0.8em) + l.body
    block(breakable: false, body)
}

// Bloc de pixels noirs (0) et blancs (1)
#let pixels(M, taille: 0.45cm) = grid(
    columns: M.at(0).len(),
    ..M.flatten().map(v => box(width: taille, height: taille, fill: if v == 0 { black } else { white }, stroke: 0.3pt + luma(60%))),
)

// Tableau de lettres pour la figure de rotation
#let lettres(M, gras: ()) = table(
    columns: 4,
    align: center,
    inset: 4pt,
    ..M.flatten().map(c => if c in gras { [*#c*] } else { [#c] }),
)

#align(center, text(17pt)[
    *ITC MP, DS n°2 - Correction* \
])

Le sujet est composé de cinq parties indépendantes. La partie I porte sur la programmation dynamique ; les parties II à V sont extraites (avec quelques modifications) du sujet CCINP TSI 2023.

Le sujet est long : il n'est pas attendu que vous traitiez toutes les questions. Dans chaque partie, les premières questions sont les plus simples.

*Important* : pour chaque question, vous pouvez utiliser les fonctions des questions précédentes même si vous ne les avez pas toutes implémentées.

Votre code doit utiliser des noms de variables pertinents, être commenté si nécessaire, et signaler l'indentation clairement. Quelques rappels de syntaxe Python figurent en annexe.

= Programmation dynamique : plus longue sous-suite croissante

Soit `S` une liste d'entiers de longueur $n >= 1$. Une _sous-suite croissante_ de `S` est une liste `[S[`$i_1$`], S[`$i_2$`], ..., S[`$i_p$`]]` avec $0 <= i_1 < i_2 < dots < i_p <= n-1$ (on garde certains éléments de `S`, dans l'ordre) et `S[`$i_1$`]` $<=$ `S[`$i_2$`]` $<= dots <=$ `S[`$i_p$`]` (croissante au sens large).

Par exemple, `[1, 3, 4]` est une sous-suite croissante de la liste

#align(center)[`S = [1, 1, 9, 2, 3, 12, 1, 3, 5, 4, 8]`]

qui servira d'exemple dans toute la partie.

Une _plus longue sous-suite croissante_ (abrégée PLSC) est une sous-suite croissante de longueur maximale.

#question[
    Donner, sans justification, une PLSC de `S` et sa longueur.
]

#correction[
    Par exemple `[1, 1, 2, 3, 3, 5, 8]` (indices 0, 1, 3, 4, 7, 8, 10), de longueur 7. (`[1, 1, 2, 3, 3, 4, 8]` convient aussi.)
]


On propose l'algorithme glouton suivant :

```python
def glouton(S):
    SC = [S[0]]
    for x in S[1:]:
        if x >= SC[-1]:
            SC.append(x)
    return SC
```

#question[
    Que renvoie `glouton(S)` pour la liste `S` de l'exemple ? Quelle est la complexité de `glouton` en fonction de $n$ ? Expliquer pourquoi cet algorithme ne renvoie pas toujours une PLSC.
]

#correction[
    `glouton(S)` renvoie `[1, 1, 9, 12]`, de longueur 4.

    La boucle fait $n - 1$ tours, chacun en $O(1)$ (comparaison et `append`) : la complexité est $O(n)$ (la copie `S[1:]` est aussi en $O(n)$).

    L'algorithme prend un élément dès qu'il le peut et ne revient jamais sur ce choix. Ici, prendre 9 empêche ensuite de prendre 2, 3, 3, 5, 8 : un élément trop grand pris au début peut bloquer toute la suite.
]


On va donc résoudre le problème par programmation dynamique. Pour $0 <= k <= n-1$, on note `Pl[k]` la longueur d'une plus longue sous-suite croissante de `S` _qui se termine par_ `S[k]` (elle doit donc utiliser l'élément `S[k]`, et c'est son dernier élément).

#question[
    Que vaut `Pl[0]` ? Pourquoi a-t-on `Pl[k]` $>= 1$ pour tout $k$ ?
]

#correction[
    `Pl[0] = 1` : la seule sous-suite qui se termine par `S[0]` est `[S[0]]`.

    Pour tout $k$, la liste `[S[k]]` à un élément est une sous-suite croissante qui se termine par `S[k]`, donc `Pl[k]` $>= 1$.
]


#question[
    Expliquer pourquoi, pour tout $1 <= k <= n-1$ :
    $ #raw("Pl[k]") = 1 + max {#raw("Pl[i]") | 0 <= i <= k-1 "et" #raw("S[i]") <= #raw("S[k]")} $
    avec la convention que ce maximum vaut 0 si aucun indice $i$ ne convient.
]

#correction[
    Soit une sous-suite croissante de longueur maximale `Pl[k]` se terminant par `S[k]`.
    - Si elle est réduite à `[S[k]]`, elle est de longueur $1 = 1 + 0$.
    - Sinon, son avant-dernier élément est un `S[i]` avec $i < k$ et `S[i]` $<=$ `S[k]`. En retirant `S[k]`, on obtient une sous-suite croissante se terminant par `S[i]`, de longueur `Pl[k] - 1` $<=$ `Pl[i]`.

    Dans les deux cas, `Pl[k]` $<= 1 + max{...}$.

    Réciproquement, pour tout $i < k$ tel que `S[i]` $<=$ `S[k]`, on peut ajouter `S[k]` à la fin d'une plus longue sous-suite croissante se terminant par `S[i]`. On obtient une sous-suite croissante se terminant par `S[k]`, de longueur `Pl[i] + 1`. Donc `Pl[k]` $>= 1 + max{...}$, d'où l'égalité.
]


#question[
    Recopier et compléter le tableau suivant pour la liste `S` de l'exemple.
    #align(center, table(
        columns: 12,
        align: center,
        [`k`], [0], [1], [2], [3], [4], [5], [6], [7], [8], [9], [10],
        [`S[k]`], [1], [1], [9], [2], [3], [12], [1], [3], [5], [4], [8],
        [`Pl[k]`], [], [], [], [], [], [], [], [], [], [], [],
    ))
]

#correction[
    #align(center, table(
        columns: 12,
        align: center,
        [`k`], [0], [1], [2], [3], [4], [5], [6], [7], [8], [9], [10],
        [`S[k]`], [1], [1], [9], [2], [3], [12], [1], [3], [5], [4], [8],
        [`Pl[k]`], [1], [2], [3], [3], [4], [5], [3], [5], [6], [6], [7],
    ))
]


#question[
    Écrire une fonction `recherche(S:list, Pl:list, k:int) -> int` qui renvoie $max {#raw("Pl[i]") | 0 <= i <= k-1 "et" #raw("S[i]") <= #raw("S[k]")}$, ou 0 si aucun indice $i$ ne convient. On suppose que `Pl` contient déjà (au moins) les valeurs `Pl[0]`, ..., `Pl[k-1]`.
]

#correction[
    ```python
def recherche(S, Pl, k):
    m = 0
    for i in range(k):
        if S[i] <= S[k] and Pl[i] > m:
            m = Pl[i]
    return m
```
]


#question[
    Écrire une fonction `calcul_pl(S:list) -> list` qui calcule et renvoie la liste `Pl`.
]

#correction[
    On calcule les `Pl[k]` dans l'ordre croissant de $k$ : quand on calcule `Pl[k]`, les valeurs `Pl[0]`, ..., `Pl[k-1]` sont déjà dans la liste.
    ```python
def calcul_pl(S):
    Pl = []
    for k in range(len(S)):
        Pl.append(1 + recherche(S, Pl, k))
    return Pl
```
]


#question[
    En déduire une fonction `PLSC(S:list) -> int` qui renvoie la longueur des PLSC de `S`. Quelle est sa complexité en fonction de $n$ ? Justifier.
]

#correction[
    Une PLSC se termine par l'un des `S[k]` : sa longueur est le maximum des `Pl[k]`.
    ```python
def PLSC(S):
    Pl = calcul_pl(S)
    m = Pl[0]
    for x in Pl:
        if x > m:
            m = x
    return m
```
    `recherche(S, Pl, k)` fait $k$ tours de boucle en $O(1)$. `calcul_pl` coûte donc $sum_(k=0)^(n-1) O(k) = O(n^2)$, et le calcul du maximum $O(n)$. La complexité totale est $O(n^2)$.
]


#question[
    Écrire une fonction `une_plsc(S:list) -> list` qui renvoie une PLSC de `S` (la liste de ses éléments, dans l'ordre).

    _Indication_ : on pourra partir d'un indice $k$ pour lequel `Pl[k]` est maximal, puis chercher un indice $i < k$ tel que `S[i]` $<=$ `S[k]` et `Pl[i] = Pl[k] - 1`, et recommencer.
]

#correction[
    On part d'un indice $k$ où `Pl[k]` est maximal. Tant que `Pl[k]` $> 1$, d'après la question 4, il existe $i < k$ tel que `S[i]` $<=$ `S[k]` et `Pl[i] = Pl[k] - 1` : c'est l'élément précédent d'une PLSC se terminant par `S[k]`. On construit la sous-suite à l'envers, puis on la retourne.
    ```python
def une_plsc(S):
    Pl = calcul_pl(S)
    k = 0
    for i in range(len(S)):
        if Pl[i] > Pl[k]:
            k = i
    res = [S[k]]
    while Pl[k] > 1:
        i = k - 1
        while not (S[i] <= S[k] and Pl[i] == Pl[k] - 1):
            i = i - 1
        k = i
        res.append(S[k])
    res.reverse()
    return res
```
    Sur l'exemple, on obtient `[1, 1, 2, 3, 3, 4, 8]`. La reconstruction est en $O(n)$ en tout, car $k$ ne fait que décroître, donc la complexité totale reste $O(n^2)$.
]


#question[(difficile) *Théorème d'Erdős–Szekeres*

    Montrer que toute liste `S` de longueur $n$ contient une sous-suite croissante ou une sous-suite décroissante (au sens large) de longueur au moins $floor(sqrt(n))$.

    _Indication_ : on pourra considérer les couples $(a_i, b_i)$, où $a_i$ est la longueur de la plus longue sous-suite croissante se terminant par `S[i]`, et $b_i$ la longueur de la plus longue sous-suite décroissante se terminant par `S[i]`, et montrer qu'ils sont deux à deux distincts.
]

#correction[
    Soit $i < j$.
    - Si `S[i]` $<=$ `S[j]`, on peut ajouter `S[j]` à une plus longue sous-suite croissante se terminant par `S[i]` : $a_j >= a_i + 1$.
    - Sinon, `S[i]` $>$ `S[j]`, donc on peut ajouter `S[j]` à une plus longue sous-suite décroissante se terminant par `S[i]` : $b_j >= b_i + 1$.

    Dans les deux cas $(a_i, b_i) != (a_j, b_j)$ : les $n$ couples sont deux à deux distincts.

    Soit $m = floor(sqrt(n))$, de sorte que $m^2 <= n$. Si tous les $a_i$ et tous les $b_i$ étaient $<= m - 1$, les $n$ couples distincts seraient à valeurs dans ${1, ..., m-1}^2$, qui n'a que $(m-1)^2 < m^2 <= n$ éléments : c'est impossible.

    Il existe donc $i$ avec $a_i >= m$ ou $b_i >= m$, d'où une sous-suite croissante ou décroissante de longueur au moins $floor(sqrt(n))$.
]


= Requêtes SQL

Une entreprise de vente en ligne vend des meubles, tous identifiés par une référence et par un QR code. Tous les clients sont identifiés par leur numéro de sécurité sociale, et tous les achats s'effectuent à l'aide d'une carte de crédit. L'entreprise met en œuvre différents tests afin d'éviter les erreurs de numéros de sécurité sociale (partie III), de numéros de carte de crédit (partie IV) ou de QR codes (partie V).

Elle possède une base de données constituée de trois tables : `clients`, `produits` et `ventes`.

La table `clients` est constituée de 5 attributs :
- `id` : de type `INTEGER`, clé primaire ;
- `num_secu` : de type `INTEGER`, le numéro de sécurité sociale du client (entier de 15 chiffres) ;
- `nom` : de type `TEXT` ;
- `prenom` : de type `TEXT` ;
- `num_CB` : de type `INTEGER`, le numéro de carte de crédit du client.

La table `produits` est constituée de 5 attributs :
- `id` : de type `INTEGER`, clé primaire ;
- `ref_produit` : de type `INTEGER` ;
- `nom_produit` : de type `TEXT` ;
- `qrcode` : de type `TEXT` (nom du fichier image du QR code) ;
- `prix` : de type `DECIMAL`.

La table `ventes` est constituée de 3 attributs :
- `date` : de type `TEXT` ;
- `ref_produit` : de type `INTEGER`, clé étrangère faisant référence à l'attribut `id` de la table `produits` (attention : *pas* à l'attribut `ref_produit` de cette table) ;
- `num_client` : de type `INTEGER`, clé étrangère faisant référence à l'attribut `id` de la table `clients`.

Les dates de la table `ventes` sont des chaînes de 10 caractères au format année-mois-jour, par exemple `'2019-06-01'` ou `'2022-12-30'`. On rappelle que SQL compare les chaînes de caractères selon l'ordre lexicographique : par exemple `'2019-06-13' < '2019-07-13'` est vrai.

Voici un extrait du contenu des tables :

#block(breakable: false)[
#set text(size: 10pt)
#align(center, table(
        columns: 5,
        align: center,
        inset: 4pt,
        table.cell(colspan: 5)[*Table `clients`*],
        [*id*], [*num_secu*], [*nom*], [*prenom*], [*num_CB*],
        [1], [286128817863441], [Eldyn], [Sophie], [6767342589219928],
        [2], [298082934500890], [Gomez], [Maria], [2324563490665454],
        [3], [298082934500896], [Ruiza], [Flor], [9889454573204522],
        [4], [109086723487917], [Kovitz], [Boris], [6789543778653678],
        [5], [175105642102321], [Mottreff], [Erwan], [4745342178563217],
        [6], [189027511732543], [Settin], [Michel], [7856432167453492],
        [7], [191017511318196], [Valérie], [Georges], [8787564521392354],
        [...], [...], [...], [...], [...],
    ))
#align(center, grid(
    columns: 2,
    gutter: 1.5em,
    align: top,
        table(
            columns: 5,
            align: center,
            inset: 4pt,
            table.cell(colspan: 5)[*Table `produits`*],
            [*id*], [*ref_produit*], [*nom_produit*], [*qrcode*], [*prix*],
            [1], [27], [Buffet chêne], [27.jpg], [320],
            [2], [102], [Chaise rustique], [102.jpg], [65],
            [3], [453], [Table ronde], [453.jpg], [75],
            [4], [756], [Table ovale], [756.jpg], [120],
            [5], [921], [Coffret Bali], [921.jpg], [170],
            [...], [...], [...], [...], [...],
        ),
        table(
            columns: 3,
            align: center,
            inset: 4pt,
            table.cell(colspan: 3)[*Table `ventes`*],
            [*date*], [*ref_produit*], [*num_client*],
            [2020-05-15], [2], [2],
            [2020-06-17], [3], [1],
            [2020-06-21], [3], [7],
            [2020-07-19], [4], [5],
            [2020-08-19], [5], [5],
            [2020-09-05], [4], [6],
            [...], [...], [...],
        ),
))
]

#question[
    Écrire une requête SQL qui renvoie le numéro de carte de crédit de toutes les personnes de la table `clients` dont le numéro de sécurité sociale commence par 2.

    _Indication_ : un entier de 15 chiffres commence par 2 si et seulement s'il est compris entre $2 times 10^14$ (inclus) et $3 times 10^14$ (exclu). On pourra écrire $2 times 10^14$ sous la forme `200000000000000`.
]

#correction[
    ```sql
SELECT num_CB
FROM clients
WHERE num_secu >= 200000000000000 AND num_secu < 300000000000000;
```
    Sur l'extrait : les cartes de Sophie Eldyn, Maria Gomez et Flor Ruiza.
]


#question[
    Écrire une requête SQL qui renvoie le nom et le prénom de toutes les personnes ayant effectué au moins un achat, sans doublon.
]

#correction[
    ```sql
SELECT DISTINCT nom, prenom
FROM clients
JOIN ventes ON clients.id = ventes.num_client;
```
]


#question[
    Écrire une requête SQL qui renvoie, pour chaque vente effectuée entre le 1#super[er] juin 2020 et le 30 juillet 2020 (inclus), le numéro de carte de crédit du client et le nom du produit vendu.
]

#correction[
    ```sql
SELECT num_CB, nom_produit
FROM ventes
JOIN clients ON clients.id = ventes.num_client
JOIN produits ON produits.id = ventes.ref_produit
WHERE date >= '2020-06-01' AND date <= '2020-07-30';
```
    Attention, `ventes.ref_produit` fait référence à `produits.id`, et non à `produits.ref_produit`. Sur l'extrait, on obtient 3 lignes (deux « Table ronde » et une « Table ovale »).
]


#question[
    Écrire une requête SQL qui renvoie, pour chaque client ayant effectué au moins un achat, son nom, son prénom et le montant total de ses achats, du plus gros montant au plus petit.
]

#correction[
    ```sql
SELECT nom, prenom, SUM(prix) AS total
FROM ventes
JOIN clients ON clients.id = ventes.num_client
JOIN produits ON produits.id = ventes.ref_produit
GROUP BY clients.id
ORDER BY total DESC;
```
    On regroupe par `clients.id` (et pas par nom) car deux clients peuvent être homonymes. Sur l'extrait, Erwan Mottreff arrive en tête avec $120 + 170 = 290$.
]


#question[
    Écrire une requête SQL qui renvoie le nom des produits vendus au moins deux fois, avec leur nombre de ventes.
]

#correction[
    ```sql
SELECT nom_produit, COUNT(*) AS nb
FROM ventes
JOIN produits ON produits.id = ventes.ref_produit
GROUP BY produits.id
HAVING COUNT(*) >= 2;
```
    La condition porte sur un agrégat : elle se met dans `HAVING`, pas dans `WHERE`. Sur l'extrait : Table ronde (2) et Table ovale (2).
]


= Tests de numéro de sécurité sociale

En France, le numéro de sécurité sociale est formé du numéro d'inscription (NIR) à 13 chiffres et d'une clé de contrôle à 2 chiffres. Le NIR, créé à partir de l'état civil, est composé de la façon suivante :
- sexe (1#super[er] chiffre) ;
- année de naissance (les deux chiffres suivants) ;
- mois de naissance (les deux chiffres suivants) ;
- lieu de naissance (les cinq chiffres suivants : 2 chiffres pour le code du département de naissance#footnote[Pour simplifier, on suppose que les deux départements corses 2A et 2B sont représentés par le code 20, comme avant 1976.], suivis de 3 chiffres pour le code officiel de la commune) ;
- numéro d'ordre permettant de distinguer les personnes nées au même lieu à la même période (les 3 chiffres suivants).

Les deux derniers chiffres, compris entre 01 et 97, forment la _clé de contrôle_, qui permet de contrôler l'exactitude du numéro de sécurité sociale.
Pour obtenir cette clé, on calcule le reste de la division par 97 du nombre formé par les 13 premiers chiffres. La clé est égale à 97 moins ce reste.

_Exemple_ : soit le numéro de sécurité sociale à 13 chiffres `"2 91 01 75 018 002"`. Le reste de la division de 2910175018002 par 97 est égal à 29. La clé vaut donc $97 - 29 = 68$, et le numéro de sécurité sociale complet est `"2 91 01 75 018 002 68"`.

Dans cette partie, un numéro de sécurité sociale est donné sous la forme d'une chaîne de caractères composée uniquement de chiffres, avec des espaces séparant les différents éléments du numéro. On rappelle qu'il est possible de transformer un nombre entier en une chaîne de caractères (fonction `str`) et réciproquement (fonction `int`).

#question[
    Écrire une fonction `num_secu(ch:str) -> int` qui, à partir de la chaîne de caractères d'un numéro de sécurité sociale, renvoie ce numéro sous la forme d'un entier. Le programme devra parcourir la chaîne de caractères en supprimant les espaces, puis la transformer en un nombre entier.
    ```python
    >>> num_secu("2 91 01 75 018 002")
    2910175018002
    ```
]

#correction[
    ```python
def num_secu(ch):
    s = ""
    for c in ch:
        if c != " ":
            s = s + c
    return int(s)
```
]


#question[
    Écrire une fonction `clef(n:int) -> int` qui renvoie la clé d'un numéro de sécurité sociale à 13 chiffres donné sous forme d'entier.
    ```python
    >>> clef(2910175018002)
    68
    ```
]

#correction[
    ```python
def clef(n):
    return 97 - n % 97
```
]


#question[
    Écrire une fonction `num_secu_complet(n:int) -> int` qui renvoie le numéro complet (15 chiffres, clé comprise) correspondant au numéro `n` à 13 chiffres.
    ```python
    >>> num_secu_complet(2910175018002)
    291017501800268
    ```
]

#correction[
    Ajouter deux chiffres à droite revient à multiplier par 100.
    ```python
def num_secu_complet(n):
    return n * 100 + clef(n)
```
]


#question[
    Écrire une fonction `test_num_secu(ch:str) -> bool` qui détermine si un numéro de sécurité sociale complet, donné sous forme de chaîne de caractères, est correct.
    ```python
    >>> test_num_secu('2 91 01 75 018 002 68')
    True
    >>> test_num_secu('2 91 01 75 018 002 93')
    False
    ```
]

#correction[
    Les deux derniers chiffres du numéro complet `n` sont `n % 100`, et les 13 premiers forment `n // 100`.
    ```python
def test_num_secu(ch):
    n = num_secu(ch)
    return clef(n // 100) == n % 100
```
    (On peut aussi écrire `return num_secu_complet(n // 100) == n`.)
]


= Tests de numéro de carte de crédit

Pour savoir si un numéro de carte de crédit est valide, on utilise très souvent l'algorithme de Luhn. Comme pour le numéro de sécurité sociale, il y a une clé, appelée _somme de contrôle_ (_checksum_ en anglais), qui fait partie du numéro d'une carte de crédit. Ce numéro est un entier composé de 16 chiffres, dont le dernier est la clé.

Le principe de l'algorithme de Luhn est le suivant. On lit les chiffres du numéro de la droite vers la gauche :
- les chiffres « d'indice impair » sont le 1#super[er], le 3#super[e], le 5#super[e]... chiffres en partant de la droite (le chiffre le plus à droite est donc d'indice impair) ;
- les chiffres « d'indice pair » sont le 2#super[e], le 4#super[e], le 6#super[e]... chiffres en partant de la droite.

On double tous les chiffres d'indice pair ; si l'un des nombres obtenus est supérieur à 9, on le remplace par la somme de ses deux chiffres (par exemple, 16 est remplacé par $1 + 6 = 7$). On calcule alors la somme de tous les nombres obtenus (chiffres d'indice impair inchangés et chiffres d'indice pair traités). Le numéro est valide si et seulement si cette somme est un multiple de 10.

_Exemple_ : soit le nombre 4762 (on se limite à 4 chiffres, mais le raisonnement est identique pour 16 chiffres). Les chiffres d'indice impair sont $[2, 7]$ et ceux d'indice pair sont $[6, 4]$. Après doublement, les chiffres d'indice pair deviennent $[12, 8]$, puis $[3, 8]$ car $1 + 2 = 3$. La somme vaut $2 + 7 + 3 + 8 = 20$, qui est un multiple de 10 : le nombre 4762 est correct au sens de l'algorithme de Luhn.

#question[
    Écrire une fonction `num_en_liste(n:int) -> list` qui transforme un nombre entier en la liste de ses chiffres.
    ```python
    >>> num_en_liste(4532015112830465)
    [4, 5, 3, 2, 0, 1, 5, 1, 1, 2, 8, 3, 0, 4, 6, 5]
    ```
]

#correction[
    ```python
def num_en_liste(n):
    L = []
    for c in str(n):
        L.append(int(c))
    return L
```
    Variante sans chaîne de caractères : on récupère les chiffres avec `n % 10` et `n // 10`, puis on retourne la liste.
]


#question[
    Écrire une fonction `tuple_pairs_impairs(n:int) -> tuple` qui renvoie un couple formé de la liste des chiffres d'indice pair et de la liste des chiffres d'indice impair d'un numéro de carte de crédit, chacune dans l'ordre de lecture de la droite vers la gauche.
    ```python
    >>> tuple_pairs_impairs(4532015112830465)
    ([6, 0, 8, 1, 5, 0, 3, 4], [5, 4, 3, 2, 1, 1, 2, 5])
    ```
]

#correction[
    Le chiffre d'indice $k$ en partant de la droite ($k = 0$ pour le plus à droite) est `L[len(L) - 1 - k]`. Il est « d'indice impair » au sens de l'énoncé quand $k$ est pair.
    ```python
def tuple_pairs_impairs(n):
    L = num_en_liste(n)
    pairs = []
    impairs = []
    for k in range(len(L)):
        c = L[len(L) - 1 - k]
        if k % 2 == 0:
            impairs.append(c)
        else:
            pairs.append(c)
    return (pairs, impairs)
```
]


#question[
    Écrire une fonction `cree_dico(n:int) -> dict` qui, à partir d'un numéro de carte de crédit, crée un dictionnaire avec deux clés, `'pair'` et `'impair'`. La valeur associée à la clé `'pair'` est la liste des chiffres d'indice pair du numéro, et celle associée à la clé `'impair'` est la liste des chiffres d'indice impair.
    ```python
    >>> cree_dico(4532015112830465)
    {'pair': [6, 0, 8, 1, 5, 0, 3, 4], 'impair': [5, 4, 3, 2, 1, 1, 2, 5]}
    ```
]

#correction[
    ```python
def cree_dico(n):
    pairs, impairs = tuple_pairs_impairs(n)
    return {'pair': pairs, 'impair': impairs}
```
]


#question[
    Écrire une fonction `traitement_nb_pairs(d:dict) -> dict` qui multiplie par 2 tous les chiffres de la liste associée à la clé `'pair'` du dictionnaire `d` ; si un nombre obtenu est supérieur à 9, il est remplacé par la somme de ses deux chiffres. La liste associée à la clé `'impair'` n'est pas modifiée. La fonction renvoie le dictionnaire obtenu.
    ```python
    >>> un_dico = cree_dico(4532015112830465)
    >>> traitement_nb_pairs(un_dico)
    {'pair': [3, 0, 7, 2, 1, 0, 6, 8], 'impair': [5, 4, 3, 2, 1, 1, 2, 5]}
    ```
]

#correction[
    Pour un nombre $x$ entre 10 et 18, la somme de ses chiffres est `x // 10 + x % 10` (ou $x - 9$).
    ```python
def traitement_nb_pairs(d):
    nouv = []
    for c in d['pair']:
        x = 2 * c
        if x > 9:
            x = x // 10 + x % 10
        nouv.append(x)
    d['pair'] = nouv
    return d
```
]


#question[
    Écrire une fonction `test_num_carte_credit(n:int) -> bool` qui utilise l'algorithme de Luhn pour savoir si un numéro de carte de crédit est correct. Vous devez utiliser la fonction `traitement_nb_pairs`.
    ```python
    >>> test_num_carte_credit(4532015112830465)
    True
    ```
]

#correction[
    ```python
def test_num_carte_credit(n):
    d = traitement_nb_pairs(cree_dico(n))
    s = 0
    for c in d['pair']:
        s = s + c
    for c in d['impair']:
        s = s + c
    return s % 10 == 0
```
    Sur l'exemple, $s = 27 + 23 = 50$.
]


= Tests de QR code

Un QR code (_Quick Response code_) est un code-barres en deux dimensions, composé de modules noirs disposés dans un carré à fond blanc. Les QR codes peuvent être partiellement raturés ou déchirés, car ils acceptent un certain taux d'erreurs. Il en existe 40 versions ; nous nous restreignons ici à la version 1, qui utilise une matrice de $21 times 21$ modules.

#figure(caption: [QR code version 1])[#image("qrcode.png", width: 22%)]

L'image du QR code de la figure 1 est en fait une image de $420 times 420$ pixels : pour qu'un QR code soit plus visible, chaque module est représenté par un bloc de $20 times 20$ pixels identiques (on a bien $420 = 21 times 20$). Chaque module représente une valeur binaire : *1 pour le blanc et 0 pour le noir*.

Un QR code contient en particulier trois _motifs de positionnement_ de $7 times 7$ modules, placés en haut à gauche, en haut à droite et en bas à gauche du QR code (figure 1).

Dans toute cette partie, un QR code est représenté par une liste de listes `mat` de taille $21 times 21$ ne contenant que des 0 et des 1 : `mat[i][j]` est la valeur du module situé à la ligne `i` et à la colonne `j` (la ligne 0 étant en haut et la colonne 0 à gauche). On note `mat1` la liste de listes associée au QR code de la figure 1.

#question[
    Écrire une fonction `init(n:int) -> list` qui renvoie une liste de `n` listes distinctes, chacune contenant `n` fois la valeur 0. Cette liste de listes représente une matrice de taille $n times n$.
    ```python
    >>> init(4)
    [[0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]]
    ```
]

#correction[
    ```python
def init(n):
    M = []
    for i in range(n):
        M.append([0] * n)   # une nouvelle liste à chaque tour
    return M
```
    Attention, `[[0] * n] * n` ne convient pas : les `n` lignes seraient alors la même liste.
]


Pour lire une image, on dispose d'un module `Gestion_QRCode`, utilisé dans le programme suivant :

```python
from Gestion_QRCode import *
img = open("./Image/ccinp.png")    # lecture de l'image
largeur, hauteur = img.size        # taille de l'image : ici (420, 420)
```

Si `img` est une image, l'appel `img.getpixel(x, y)` renvoie la couleur du pixel situé à la colonne `x` et à la ligne `y` de l'image (l'origine étant en haut à gauche), sous la forme d'un triplet `(r, v, b)` : `(0, 0, 0)` pour un pixel noir et `(255, 255, 255)` pour un pixel blanc.

#question[
    Écrire une fonction `charge_valeur(img) -> list` qui prend en paramètre l'image d'un QR code de $420 times 420$ pixels et renvoie la liste de listes $21 times 21$ correspondante, contenant 1 pour un module blanc et 0 pour un module noir. On rappelle que tous les pixels d'un même bloc de $20 times 20$ pixels sont identiques.
]

#correction[
    Le module de la ligne `i` et de la colonne `j` correspond au bloc de pixels dont le coin supérieur gauche est le pixel de colonne `20*j` et de ligne `20*i`. Attention à l'ordre des arguments de `getpixel` : la colonne d'abord.
    ```python
def charge_valeur(img):
    M = init(21)
    for i in range(21):
        for j in range(21):
            if img.getpixel(20 * j, 20 * i) == (255, 255, 255):
                M[i][j] = 1
    return M
```
]


On prend comme motif de positionnement celui représenté sur la figure 2.

#figure(caption: [Motif de positionnement])[
    #pixels((
        (0, 0, 0, 0, 0, 0, 0),
        (0, 1, 1, 1, 1, 1, 0),
        (0, 1, 0, 0, 0, 1, 0),
        (0, 1, 0, 0, 0, 1, 0),
        (0, 1, 0, 0, 0, 1, 0),
        (0, 1, 1, 1, 1, 1, 0),
        (0, 0, 0, 0, 0, 0, 0),
    ))
]

#question[
    Écrire une fonction `cree_bloc() -> list`, sans paramètre, qui renvoie la liste de listes $7 times 7$ représentant le motif de positionnement.
    ```python
    >>> cree_bloc()
    [[0, 0, 0, 0, 0, 0, 0],
     [0, 1, 1, 1, 1, 1, 0],
     [0, 1, 0, 0, 0, 1, 0],
     [0, 1, 0, 0, 0, 1, 0],
     [0, 1, 0, 0, 0, 1, 0],
     [0, 1, 1, 1, 1, 1, 0],
     [0, 0, 0, 0, 0, 0, 0]]
    ```
]

#correction[
    Les modules blancs sont ceux de la « couronne » : lignes et colonnes entre 1 et 5, sauf le carré central (lignes et colonnes entre 2 et 4).
    ```python
def cree_bloc():
    B = init(7)
    for i in range(1, 6):
        for j in range(1, 6):
            if not (2 <= i <= 4 and 2 <= j <= 4):
                B[i][j] = 1
    return B
```
    On peut aussi renvoyer directement la liste de listes écrite « en dur ».
]


#question[
    Écrire une fonction `test_bloc(x:int, y:int, mat:list) -> bool` qui teste si le motif de positionnement est présent, module par module, dans le QR code `mat`, avec son coin supérieur gauche situé à la ligne `x` et à la colonne `y` (c'est-à-dire sur l'élément `mat[x][y]`).

    Les coins supérieurs gauches des trois motifs de positionnement d'un QR code correct sont en `(0, 0)` (en haut à gauche), en `(0, 14)` (en haut à droite) et en `(14, 0)` (en bas à gauche).
    ```python
    >>> test_bloc(0, 0, mat1)
    True
    >>> test_bloc(1, 3, mat1)
    False
    ```
]

#correction[
    ```python
def test_bloc(x, y, mat):
    B = cree_bloc()
    for i in range(7):
        for j in range(7):
            if mat[x + i][y + j] != B[i][j]:
                return False
    return True
```
]


#question[
    On considère qu'un QR code est bien positionné lorsque ses 3 motifs de positionnement sont effectivement présents en haut à gauche, en haut à droite et en bas à gauche (comme sur la figure 1). Écrire une fonction `test_QRcode(mat:list) -> bool` qui teste si le QR code `mat` est bien positionné.
    ```python
    >>> test_QRcode(mat1)
    True
    ```
]

#correction[
    ```python
def test_QRcode(mat):
    return test_bloc(0, 0, mat) and test_bloc(0, 14, mat) and test_bloc(14, 0, mat)
```
]


Lors de la lecture d'un QR code par un appareil dédié (scanner, caméra...), le QR code peut se trouver dans l'une des quatre positions de la figure 3, selon son orientation. On se propose de le faire tourner par rotations successives de 90° afin qu'il se retrouve dans la bonne position, celle de la figure 1.

#figure(caption: [Les 4 positions possibles lors de la lecture d'un QR code])[#image("positions.png", width: 70%)]

Dans les questions suivantes, une _procédure_ est une fonction qui modifie la liste de listes passée en paramètre et ne renvoie rien.

On illustre la rotation sur une liste de listes de taille $4 times 4$ (figure 4) ; le fonctionnement est le même pour une liste de listes de taille $21 times 21$. Lors d'une rotation de 90° dans le sens des aiguilles d'une montre, les 4 éléments `b`, `h`, `o` et `i` de la table 1 échangent leurs places : `b` prend la place de `h`, `h` celle de `o`, `o` celle de `i` et `i` celle de `b` (table 2). En notant `n = len(mat)` et `(x, y)` la position (ligne, colonne) de `b`, ces 4 éléments sont aux positions :

#align(center)[`b` : $(x, y)$ #h(1.5em) `h` : $(y, n-1-x)$ #h(1.5em) `o` : $(n-1-x, n-1-y)$ #h(1.5em) `i` : $(n-1-y, x)$]

En faisant de même pour tous les groupes de 4 éléments, on obtient la rotation complète (table 3).

#figure(kind: image, caption: [Rotation d'une liste de listes $4 times 4$])[
    #grid(
        columns: 3,
        column-gutter: 3em,
        row-gutter: 0.5em,
        lettres((("a", "b", "c", "d"), ("e", "f", "g", "h"), ("i", "j", "k", "l"), ("m", "n", "o", "p")), gras: ("b", "h", "o", "i")),
        lettres((("a", "i", "c", "d"), ("e", "f", "g", "b"), ("o", "j", "k", "l"), ("m", "n", "h", "p")), gras: ("b", "h", "o", "i")),
        lettres((("m", "i", "e", "a"), ("n", "j", "f", "b"), ("o", "k", "g", "c"), ("p", "l", "h", "d"))),
        [Table 1], [Table 2], [Table 3],
    )
]

#question[
    Écrire une procédure `tourHoraire(x:int, y:int, mat:list)` qui réalise la rotation de 90°, dans le sens des aiguilles d'une montre, des 4 éléments du groupe de l'élément `mat[x][y]`, comme expliqué ci-dessus (passage de la table 1 à la table 2 pour `tourHoraire(0, 1, mat)`).
]

#correction[
    On sauvegarde l'élément `i` (qui va être écrasé en premier), puis on décale les trois autres et on place `i` en position de `b`.
    ```python
def tourHoraire(x, y, mat):
    n = len(mat)
    tmp = mat[n-1-y][x]                  # i
    mat[n-1-y][x] = mat[n-1-x][n-1-y]    # o prend la place de i
    mat[n-1-x][n-1-y] = mat[y][n-1-x]    # h prend la place de o
    mat[y][n-1-x] = mat[x][y]            # b prend la place de h
    mat[x][y] = tmp                      # i prend la place de b
```
]


#question[
    Écrire une procédure `rotationHoraire(mat:list)` qui réalise la rotation de 90°, dans le sens des aiguilles d'une montre, de tout le QR code `mat` (passage de la table 1 à la table 3), en utilisant `tourHoraire`. Par exemple, sur la figure 3, cette procédure fait passer de la première position à la deuxième.
]

#correction[
    Il faut appliquer `tourHoraire` une fois et une seule à chaque groupe de 4 éléments. On traite la matrice par « couronnes » successives : la couronne $x$ (pour $0 <= x < n\/2$) est le bord du carré de lignes et colonnes $x$ à $n-1-x$. Sur son côté du haut (ligne $x$), on prend les éléments des colonnes $y$ de $x$ à $n-2-x$ : le dernier élément de la ligne, en colonne $n-1-x$, est déjà déplacé avec le groupe de `mat[x][x]`.
    ```python
def rotationHoraire(mat):
    n = len(mat)
    for x in range(n // 2):
        for y in range(x, n - 1 - x):
            tourHoraire(x, y, mat)
```
    Pour $n = 21$ impair, l'élément central `mat[10][10]` ne bouge pas. Erreur classique : parcourir toute la matrice, ce qui fait tourner chaque groupe 4 fois (et donc ne le change pas).
]


#question[
    Écrire une procédure `QRcode_posi(mat:list)` qui place correctement le QR code `mat`, quelle que soit sa position parmi les 4 positions possibles.

    _Indication_ : utiliser les fonctions `rotationHoraire` et `test_QRcode`.
]

#correction[
    Au pire, 3 rotations suffisent à revenir dans la bonne position.
    ```python
def QRcode_posi(mat):
    for k in range(3):
        if test_QRcode(mat):
            return
        rotationHoraire(mat)
```
    On peut aussi écrire `while not test_QRcode(mat): rotationHoraire(mat)`. Cette boucle ne termine que si `mat` est bien un QR code valide dans l'une des 4 positions.
]


#v(1em)
#align(center, text(15pt)[
    *Annexe - Rappels de syntaxe Python*
])

#table(
    columns: (1fr, auto),
    align: (left + horizon, left + horizon),
    [Convertir un entier en chaîne de caractères], [`str(12345)` renvoie `'12345'`],
    [Convertir une chaîne de caractères en entier (erreur si la chaîne contient un espace)], [`int('12345')` renvoie `12345`],
    [Quotient et reste de la division euclidienne], [`10 // 3` renvoie `3` et `10 % 3` renvoie `1`],
    [Longueur d'une liste ou d'une chaîne], [`len(L)`, `len(mot)`],
    [Ajouter un élément à la fin d'une liste], [`L.append(5)`],
    [Extraire une partie d'une liste ou d'une chaîne (_slicing_), avec `L = [6, 8, 5, 3, 7]` et `mot = 'Python'`],
    [`L[2:4]` renvoie `[5, 3]` \ `L[:3]` renvoie `[6, 8, 5]` \ `L[3:]` renvoie `[3, 7]` \ `L[-1]` renvoie `7` \ `mot[2:6]` renvoie `'thon'`],
    [Dictionnaires], [`d = {'pair': [1, 2]}` \ `d['pair']` renvoie `[1, 2]` \ `d['impair'] = [3]` ajoute une clé],
)
