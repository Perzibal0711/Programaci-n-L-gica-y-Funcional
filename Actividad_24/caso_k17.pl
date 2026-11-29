% ============================================================
% CASO K-17 - Corpus cerrado A01-A12, B13-B24
% Horas = minutos desde medianoche (18:27 = 18*60+27 = 1107)
% ============================================================
:- discontiguous evidencia/3.

% ---------- 0. UTILIDADES ----------
hm(H, M, T) :- T is H*60 + M.
min_hm(T, H, M) :- H is T // 60, M is T mod 60.
en_intervalo(T, Ini, Fin) :- T >= Ini, T =< Fin.        % extremos incluidos

% ---------- 1. RELOJES (B21: mostrada = oficial + desfase) ----------
desfase(t1,  6, b21).    desfase(c1, -4, b21).
desfase(p1, -2, b21).    desfase(g1,  9, b21).
desfase(servidor, 0, b21).   % pedestal, cerrojo, correo, fotos fijas, tickets
oficial(Reloj, Mostrada, Oficial) :-
    desfase(Reloj, D, _), Oficial is Mostrada - D.

% ---------- 2. HECHOS (cada uno con su documento) ----------
% Masa del pedestal, reloj servidor (A05)
masa(1092, 620, a05).  masa(1105, 620, a05).  masa(1106, 620, a05).
masa(1107, 580, a05).  masa(1109, 580, a05).  masa(1123, 580, a05).
% Cubierta abierta 18:21-18:29 (A06)
cubierta_abierta(1101, 1109, a06).
% Lector T1, reloj T1 SIN corregir (A07): acceso_crudo(Tarj,Sentido,Min,Reloj,Doc)
acceso_crudo(e11, salida,  1087, t1, a07).   % 18:07
acceso_crudo(b02, entrada, 1104, t1, a07).   % 18:24
acceso_crudo(b02, salida,  1117, t1, a07).   % 18:37
acceso_crudo(e11, entrada, 1120, t1, a07).   % 18:40
% Titular y préstamo de B02 (A02, A08, B14)
titular(b02, bruno, a02).
prestamo(b02, bruno, dalia, 1090, 1114, a08). % 18:10 entrega; 18:34 devolución
% Cámara C1, reloj C1 SIN corregir (A09)
camara_c1(chaqueta_amarilla, entra,          1094, a09).  % 18:14
camara_c1(chaqueta_amarilla, sale_con_funda, 1107, a09).  % 18:27
% Etiqueta K17-R en P1 (A10), cuenta compartida: NO identifica a nadie
impresion(etq_r38, k17_r, curatorial_shared, p1, 1101, a10).
% Réplica en L2 a las 17:40 (A11); L2 abierto con token V09 a las 18:16 (B22)
replica_en_l2(1060, a11).
token(v09, dalia, b22).
l2_apertura(v09, 1096, salida_k17_r, b22).
% Coartadas documentadas (A12, B13) y alegaciones NO verificadas (B14,B15,B17)
coartada(bruno,  1100, 1112, a12).
coartada(alicia, 1099, 1113, b13).
alegacion(dalia,  b17, hora_no_verificada).
alegacion(celia,  b14, testimonio_sin_vista_interior).
alegacion(fatima, b15, declaracion_propia).
usa_amarillo(esteban, b18).  usa_amarillo(gabriel, b18).
% Cadena de custodia posterior (B15, B18, A08)
declaracion_fatima(recibe_funda_de(dalia), 1113, b15).
foto_fija(entrega_funda_a_fatima, 1113, b18).
devolucion_b02(dalia, bruno, 1114, a08).
% Hallazgo del original (B16) y atributos del original (A01)
hallazgo_fisico(caja_m2, 1150, b16).
atributo_hallado(caja_m2, masa, 620, b16).
atributo_hallado(caja_m2, estrella_grabada, si, b16).
atributo_hallado(caja_m2, serie_coincidente, si, b16).
atributo_original(masa, 620, a01).
atributo_original(estrella_grabada, si, a01).
% Normativa y tickets (A03, A04, B19, B20)
norma(a03, v4, vigente,   fecha(2026,11,15), fecha(2026,12,31)).
norma(a04, v2, archivada, fecha(2026,10,12), fecha(2026,11,14)). % fin inferido
fecha_incidente(fecha(2026,11,18)).
ventana_consulta_tickets(1020, 1140, b20).               % 17:00-19:00
tickets_aprobados(k17_o, 0, b20).
emergencias_doble_firma(k17_o, 0, b20).
negativa_autorizacion(alicia, 1055, b19).
% Hechos que NO prueban intención (A05, B16, B19, B23)
no_prueba_intencion(b19). no_prueba_intencion(b23).
no_prueba_intencion(b16). no_prueba_intencion(a05).
persona(alicia). persona(bruno). persona(celia). persona(dalia).
persona(esteban). persona(fatima). persona(gabriel).

% ---------- 3. REGLAS ----------
% R1: instante del cambio = primera lectura distinta tras una estable
cambio_masa(T) :- masa(T0, M0, _), masa(T, M1, _), T > T0, M0 \= M1,
    \+ ( masa(T2, _, _), T2 > T0, T2 < T ).
% R2: el intercambio es el cambio de masa que cae con la cubierta abierta
hora_intercambio(T) :- cambio_masa(T), cubierta_abierta(I, F, _),
    en_intervalo(T, I, F).
% R3: acceso corregido a hora oficial
acceso_oficial(Tarj, E, S) :-
    acceso_crudo(Tarj, entrada, Ec, R, _), acceso_crudo(Tarj, salida, Sc, R, _),
    Sc > Ec, oficial(R, Ec, E), oficial(R, Sc, S).
% R4: quién portaba la tarjeta (titular salvo préstamo)
portador_en(Tarj, P, T) :- prestamo(Tarj, _, P, D, H, _), en_intervalo(T, D, H).
portador_en(Tarj, P, T) :- titular(Tarj, P, _),
    \+ ( prestamo(Tarj, _, _, D, H, _), en_intervalo(T, D, H) ).
% R5: portador dentro de la sala en el instante T
presente_en_sala(P, T) :- acceso_oficial(Tarj, E, S), en_intervalo(T, E, S),
    portador_en(Tarj, P, E), portador_en(Tarj, P, S).
% R6: cámara C1 (corregida) coincide +-1 min con entrada/salida de la tarjeta
camara_oficial(Ev, Min) :- camara_c1(_, Ev, Mostrada, _), oficial(c1, Mostrada, Min).
camara_coincide(P) :- acceso_oficial(Tarj, E, S), portador_en(Tarj, P, E),
    camara_oficial(entra, Ce), camara_oficial(sale_con_funda, Cs),
    abs(Ce - E) =< 1, abs(Cs - S) =< 1.
% R7: token personal abrió L2 y sacó la réplica ANTES de abrir la cubierta
procedencia_replica(P) :- token(V, P, _), l2_apertura(V, T, salida_k17_r, _),
    cubierta_abierta(CI, _, _), T < CI.
% R8: la funda llega a Fátima y P devuelve B02 sin funda
entrega_posterior(P) :- declaracion_fatima(recibe_funda_de(P), T1, _),
    foto_fija(entrega_funda_a_fatima, T2, _), abs(T1 - T2) =< 1,
    devolucion_b02(P, _, T3, _), T3 >= T2, T3 - T2 =< 2.
% R9: coartada válida = cubre TODO el intervalo con la cubierta abierta
coartada_valida_doc(P, Doc) :- coartada(P, I, F, Doc),
    cubierta_abierta(CI, CF, _), I =< CI, F >= CF.
coartada_valida(P) :- coartada_valida_doc(P, _).
% R10: candidatos (incluye sospechas ingenuas que luego deben poder descartarse)
razon_posible(P, titular_de_credencial_en_sala) :-
    titular(b02, P, _), acceso_oficial(b02, _, _).
razon_posible(P, portador_de_credencial_en_sala) :-
    acceso_oficial(b02, E, _), portador_en(b02, P, E).
razon_posible(P, token_personal_retira_replica) :- procedencia_replica(P).
razon_posible(P, usa_chaqueta_amarilla) :- usa_amarillo(P, _).
posible_autor(P) :- setof(X, R^razon_posible(X, R), L), member(P, L).
% R11: evidencias convergentes, cada una con sus documentos
evidencia(P, credencial_en_sala_durante_cambio, [a07,a08,b21]) :-
    hora_intercambio(T), presente_en_sala(P, T).
evidencia(P, camara_coincide_con_lector, [a09,a07,b21]) :- camara_coincide(P).
evidencia(P, replica_retirada_con_token, [b22,a11])     :- procedencia_replica(P).
evidencia(P, funda_entregada_y_b02_devuelta, [b15,b18,a08]) :- entrega_posterior(P).
evidencia(P, sin_coartada_documentada, [a12,b13])       :- \+ coartada_valida(P).
% REGLA PRINCIPAL: el autor se INFIERE; nunca se declara como hecho
autor_con_evidencia(P) :- posible_autor(P),
    evidencia(P, credencial_en_sala_durante_cambio, _),
    evidencia(P, camara_coincide_con_lector, _),
    evidencia(P, replica_retirada_con_token, _),
    evidencia(P, funda_entregada_y_b02_devuelta, _),
    evidencia(P, sin_coartada_documentada, _).
explicacion(P, Fuentes) :- autor_con_evidencia(P),
    findall(D, ( evidencia(P, _, Ds), member(D, Ds) ), L), sort(L, Fuentes).
% R12: descartado (evidencia EN CONTRA) frente a no_demostrado (falta evidencia)
descartado(P, coartada_documentada(Doc)) :- coartada_valida_doc(P, Doc).
descartado(P, titular_pero_no_portador) :- titular(b02, P, _),
    acceso_oficial(b02, E, _), \+ portador_en(b02, P, E).
estado_hipotesis(P, autor_con_evidencia) :- autor_con_evidencia(P), !.
estado_hipotesis(P, descartado(M))       :- descartado(P, M), !.
estado_hipotesis(P, no_demostrado)       :- posible_autor(P).
estado_coartada(P, valida)                :- coartada_valida(P), !.
estado_coartada(P, alegada_no_verificada) :- alegacion(P, _, _), !.
estado_coartada(P, sin_registro)          :- persona(P).
% R13: ubicación del original (atributos del original + serie coincidente)
ubicacion_del_original(Lugar) :- hallazgo_fisico(Lugar, _, _),
    atributo_hallado(Lugar, serie_coincidente, si, _),
    \+ ( atributo_original(A, V, _), \+ atributo_hallado(Lugar, A, V, _) ).
% R14: autorización. Los ceros de B20 son un "falso demostrado" (consulta
%      explícita 17:00-19:00), no una simple ausencia de datos en la base.
norma_aplicable(Id, V) :- norma(Id, V, vigente, I, F), fecha_incidente(D),
    I @=< D, D @=< F.
sustitucion_autorizada(si(ticket_sec)) :- norma_aplicable(a03, _),
    tickets_aprobados(k17_o, N, _), N > 0.
sustitucion_autorizada(si(emergencia)) :- norma_aplicable(a03, _),
    emergencias_doble_firma(k17_o, N, _), N > 0.
sustitucion_autorizada(no(sin_ticket_ni_emergencia(b20))) :-
    norma_aplicable(a03, _),
    cubierta_abierta(CI, _, _), ventana_consulta_tickets(VI, VF, _),
    en_intervalo(CI, VI, VF),
    tickets_aprobados(k17_o, 0, _), emergencias_doble_firma(k17_o, 0, _).
% R15: la intención nunca queda demostrada con este corpus
intencion_no_demostrada(P) :- autor_con_evidencia(P),
    once(no_prueba_intencion(_)).