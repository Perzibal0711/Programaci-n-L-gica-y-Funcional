%Caso 1

padece(pedro,gripe).
padece(pedro,hepatitis).
padece(juan,hepatitis).
padece(maria,gripe).
padece(carlos,intoxicacion).
sintoma_de(fiebre,gripe).
sintoma_de(cansancion,hepatitis).
sintoma_de(diarrea,intoxicacion).
sintoma_de(cansancion,gripe).
suprime(aspirina,fiebre).
suprime(lomotil,diarrea).


%Un fármaco alivia una enfermedad si la enfermedad tiene un síntoma que 
%sea suprimido por el fármaco.
alivia(FARMA, ENFERME):-
    sintoma_de(SINTO, ENFERME),
    suprime(FARMA,SINTO).

%Una persona debería tomar un fármaco si padece una enfermedad que sea
%aliviada por el fármaco.
deberia_tomar(PERSO, FARMA):-
    padece(PERSO,ENFERME),
    alivia(FARMA, ENFERME).

tiene_sintomas(PERSO, SINTO):-
    padece(PERSO,ENFERME),
    sintoma_de(SINTO,ENFERME).

comparte_sintomas(PERSO1,PERSO2,ENFERME):-
    PERSO1 \= PERSO2,
    sintoma_de(PERSO1,ENFERME).
    sintoma_de(PERSO2,ENFERME).


% 1) Dolencias de una persona
dolencias(PERSO, LIST) :-
    setof(E, padece(PERSO, E), LIST).

% 2) Personas que padecen una ENFERME
quienes_padecen(ENFERME, LIST) :-
    setof(P, padece(P, ENFERME), LIST).

% 3) Síntomas de una persona
sintomas(PERSO, LIST) :-
    setof(S, tiene_sintomas(PERSO, S), LIST).

% 4 y 5) Personas que tienen un síntoma (diarrea, cansancio...)
quienes_tienen_sintoma(SINTO, LIST) :-
    setof(P, tiene_sintomas(P, SINTO), LIST).

% 6) Fármacos que alivian a una persona
farmacos_para(PERSO, LIST) :-
    setof(F, deberia_tomar(PERSO, F), LIST).

% 7) Síntomas comunes a dos personas
sintomas_comunes(PERSO1, PERSO2, LIST) :-
    P1 \= P2,
    setof(S, (tiene_sintomas(PERSO1, S), tiene_sintomas(PERSO2, S)), LIST).

%Caso 2

rufian(bartolo).
rufian(bertoldo).
nobles(romero).
nobles(bertoldo).
plebeyo(bartolo).
damas(gertrudis).
damas(julieta).
hemosa(julieta).

%Los plebeyos desean a cualquier dama, mientras que los nobles sólo a
%aquellas que son hermosas.

plebeyos_desean(PLEBE, DAMA):-
    plebeyo(PLEBE),
    dama(DAMA).

nobles_desean(PLEBE, DAMA):-
    nobles(PLEBE),
    dama(DAMA),
    hemosa(DAMA).


%Los rufianes, para satisfacer sus instintos, raptan a las personas a
%las que desean.





