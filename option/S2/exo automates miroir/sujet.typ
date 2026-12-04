#set page(paper: "a4", numbering: "1")
#set document(title: "Exercice : préfixes et suffixes transposés")
#set heading(numbering: "I.1)")
#import "../../../utils.typtp": *

#align(center, text(17pt)[
    *Exercice d'entraînement : préfixes et suffixes transposés*
])

Cet exercice est extrait du sujet Mines-Ponts 2011 (option informatique MP).

On considère dans cet exercice des mots définis sur l'alphabet $Sigma = {a, b}$.

Le _transposé_ (ou _miroir_) d'un mot $u = u_1 dots u_n$, où les $u_i$ ($1 <= i <= n$) sont des éléments de $Sigma$, est le mot, noté $tilde(u)$, qui s'écrit $u_n dots u_1$. Ainsi, le transposé de _abbbbaba_ est _ababbbba_. Un mot $u$ est un _palindrome_ s'il est identique à son transposé : $u = tilde(u)$.

Pour un entier $k$ donné, le _préfixe_ (respectivement _suffixe_) de longueur $k$ d'un mot $u$ de longueur au moins $k$ est le mot formé des $k$ premiers (respectivement derniers) symboles de $u$. Ainsi, le préfixe de longueur 3 de _abbbbaba_ est _abb_, tandis que son suffixe de longueur 4 est _baba_.

Pour tout entier $n >= 1$, on définit le langage $L_n$ sur l'alphabet $Sigma$ de la manière suivante : $L_n$ est l'ensemble des mots de longueur supérieure ou égale à $2n$ dont le suffixe de longueur $n$ est le transposé du préfixe de longueur $n$. Ainsi, _abbbbaba_ appartient à $L_1$ (car _a_ est le transposé de _a_) et à $L_2$ (car _ba_ est le transposé de _ab_), mais _abbbbaba_ n'est pas dans $L_3$.

#question[
    Donner une expression rationnelle décrivant le langage $L_1$.
]

#question[
    Construire un automate $cal(A)$ non déterministe reconnaissant le langage $L_2$. On impose que $cal(A)$ ait un seul état initial et un seul état final ; par ailleurs, les transitions de $cal(A)$ seront étiquetées par des éléments de $Sigma$.
]

#question[
    Déterminiser l'automate obtenu à la question précédente. Il n'est pas nécessaire de détailler le processus de déterminisation.
]

#question[
    En s'inspirant des questions précédentes, montrer que $L_n$ est un langage rationnel pour tout $n >= 1$.
]

#question[
    Soit $n >= 1$. On considère maintenant le langage $L'_n$ formé de tous les mots de longueur strictement inférieure à $2n$, ainsi que des mots de longueur supérieure ou égale à $2n$ dont le suffixe de longueur $n$ est le transposé du préfixe de longueur $n$. Indiquer si $L'_n$ est un langage rationnel et prouver la réponse.
]

#question[
    Montrer que le langage des palindromes sur l'alphabet ${a, b}$ n'est pas rationnel.
]

#question[
    Montrer que l'intersection d'une suite infinie de langages rationnels n'est pas nécessairement un langage rationnel.
]
