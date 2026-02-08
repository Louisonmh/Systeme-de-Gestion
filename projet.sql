DROP TABLE CLIENTS CASCADE;
DROP TABLE LIVREURS CASCADE;
DROP TABLE COMMANDES CASCADE;
DROP TABLE PLATS CASCADE;
DROP TABLE RESTAURANTS CASCADE;

--#####################CREATION DES TABLES#########################

CREATE TABLE CLIENTS (
    idClient INTEGER,
    nomClient VARCHAR(80),
    prenomClient VARCHAR(30),
    adresseClient VARCHAR(120),
    CONSTRAINT pk_clients PRIMARY KEY(idClient)
    );

CREATE TABLE LIVREURS(
    idLivreur INTEGER,
    nomLivreur VARCHAR(30),
    prenomLivreur VARCHAR(30),
    CONSTRAINT pk_livreurs PRIMARY KEY(idLivreur)
    );
    
CREATE TABLE RESTAURANTS(
    idRestaurant INTEGER,
    nomRestaurant VARCHAR(30),
    adresseRestaurant VARCHAR(120),
    CONSTRAINT pk_restaurants PRIMARY KEY(idRestaurant)
    );
   
 CREATE TABLE PLATS(
    idRestaurant INTEGER,
    plat VARCHAR(50),
    prix INTEGER,
    descriptionPlat VARCHAR(300),
    CONSTRAINT pk_plats PRIMARY KEY(idRestaurant,plat),
    CONSTRAINT fk_restaurants FOREIGN KEY(idRestaurant) REFERENCES RESTAURANTS(idRestaurant)
    );
    
CREATE TABLE COMMANDES(
    idClient INTEGER,
    idLivreur INTEGER,
    idRestaurant INTEGER,
    plat VARCHAR(50),
    dateCommande Date,
    qte INTEGER,
    CONSTRAINT pk_commandes PRIMARY KEY(idClient,idLivreur,idRestaurant,plat,dateCommande), 
    CONSTRAINT fk_clients FOREIGN KEY(idClient) REFERENCES CLIENTS(idClient),
    CONSTRAINT fk_livreurs FOREIGN KEY(idlivreur) REFERENCES LIVREURS(idlivreur),
    CONSTRAINT fk_plat_restaurants FOREIGN KEY(plat, idRestaurant) REFERENCES PLATS(plat, idRestaurant)
    );

--#####################INSERTION DES TUPLES#########################

INSERT INTO CLIENTS VALUES(1,'Martin','André','13 Rue
 des coquelicots');
INSERT INTO CLIENTS VALUES(2,'Perrau','Karim','127 Avenue de la rose');
INSERT INTO CLIENTS VALUES(3,'Martin','Damien','1 Boulevard des capucines');
INSERT INTO CLIENTS VALUES(4,'Adam','Francis','53 Rue du pont');
INSERT INTO CLIENTS VALUES(5,'Sape','Louise','5 Rue des papillons');
INSERT INTO CLIENTS VALUES(6,'Daim','Louise','3 Rue de la paix');
INSERT INTO CLIENTS VALUES(7,'Durant','Camille','16 Rue de la paix');
INSERT INTO CLIENTS VALUES(8,'Gualard','Frederic','5 Route du risque');

INSERT INTO LIVREURS VALUES(1,'Signe','David');
INSERT INTO LIVREURS VALUES(2,'Lavre','Maxime');
INSERT INTO LIVREURS VALUES(3,'Lavre','Andre');
INSERT INTO LIVREURS VALUES(4,'Loris','Carl');
INSERT INTO LIVREURS VALUES(5,'Paul','Antoine');
INSERT INTO LIVREURS VALUES(6,'Maria','Jeanne');

INSERT INTO RESTAURANTS VALUES(1,'Kebab du coin','12 Rue des coquelicots');
INSERT INTO RESTAURANTS VALUES(2,'Pizzeria Mama','3 Rue du four');
INSERT INTO RESTAURANTS VALUES(3,'Pizzeria Del Italia','4 Rue de l eglise');
INSERT INTO RESTAURANTS VALUES(4,'Kebab du coin','14 Impasse des marmottes');
INSERT INTO RESTAURANTS VALUES(5,'La Poissonerie','2 Rue de l enfer');
INSERT INTO RESTAURANTS VALUES(6,'Vegan Land','6 Rue du papillons');
INSERT INTO RESTAURANTS VALUES(7,'Pasta Box','8 Chemin des champs');
INSERT INTO RESTAURANTS VALUES(8,'Papa s Burgeria','2 Allée des champs');

INSERT INTO PLATS VALUES(1,'Kebab',10,'Kebab au boeuf vegan');
INSERT INTO PLATS VALUES(2,'Soupe au onion',6,'Soupe chaude aux onions français de bourgogne');
INSERT INTO PLATS VALUES(2,'Riz',4,'Riz blanc sec');
INSERT INTO PLATS VALUES(3,'Pizza',9,'Pizza au frommage blanc');
INSERT INTO PLATS VALUES(4,'Kebab',4,'Kebab au boeuf à la vapeur');
INSERT INTO PLATS VALUES(5,'Riz', 17, 'Riz gluant accompagné de riz pas cuit');
INSERT INTO PLATS VALUES(6,'Assiette de Boeuf',3,'Assiette en porcelaine de la marque IKEA');
INSERT INTO PLATS VALUES(7,'Penne au jambon',1,'Penne venant tout droit de Rome, sur son lit');
INSERT INTO PLATS VALUES(8,'l aventurier',12,'Burger sans pain');

INSERT INTO COMMANDES VALUES(1,2,2,'Riz','2001-01-11 01:00:01',3);
INSERT INTO COMMANDES VALUES(2,1,3,'Pizza','2015-12-13 12:30:02', 1);
INSERT INTO COMMANDES VALUES(1,1,1,'Kebab','2001-11-01 18:56:12', 4);
INSERT INTO COMMANDES VALUES(3,3,2,'Soupe au onion','2005-09-13 00:00:00', 5);
INSERT INTO COMMANDES VALUES(4,4,4, 'Kebab','2000-10-03 07:12:10', 5);
INSERT INTO COMMANDES VALUES(3,4,5,'Riz','1999-01-01 11:12:00', 5);
INSERT INTO COMMANDES VALUES(5,2,6,'Assiette de Boeuf','2025-12-05 10:02:03',15);
INSERT INTO COMMANDES VALUES(6,5,7,'Penne au jambon','2000-01-01 09:54:05',2);
INSERT INTO COMMANDES VALUES(7,3,1,'Kebab','2013-10-02 21:01:01',6);
INSERT INTO COMMANDES VALUES(5,5,8,'l aventurier','2015-05-21 04:59:59',11);


--#####################REQUETES INTERESSANTES#########################

--REQUETE 1 : Trouver les clients ayant commandé des kebabs au "Kebab du coin", triés par quantité totale.

SELECT C.idClient, C.nomClient, SUM(Cmd.qte) AS nb_kebab
FROM CLIENTS C NATURAL JOIN COMMANDES Cmd NATURAL JOIN RESTAURANTS R
WHERE Cmd.plat = 'Kebab' AND R.nomRestaurant = 'Kebab du coin'
GROUP BY C.idClient, C.nomClient
ORDER BY nb_kebab DESC;

SELECT C.idClient, C.nomClient, SUM(Cmd.qte) AS nb_kebab
FROM CLIENTS C JOIN COMMANDES Cmd ON C.idClient = Cmd.idClient JOIN RESTAURANTS R ON Cmd.idRestaurant = R.idRestaurant
WHERE Cmd.plat = 'Kebab' AND R.nomRestaurant = 'Kebab du coin'
GROUP BY C.idClient, C.nomClient
ORDER BY nb_kebab DESC;

SELECT idClient, nomClient,
   	(SELECT SUM(qte) FROM COMMANDES WHERE idClient = C.idClient AND plat = 'Kebab'
    	AND idRestaurant IN (SELECT idRestaurant FROM RESTAURANTS WHERE nomRestaurant = 'Kebab du coin')) as nb_kebab
FROM CLIENTS C
WHERE idClient IN (
	SELECT idClient FROM COMMANDES
	WHERE plat = 'Kebab' AND idRestaurant IN (SELECT idRestaurant FROM RESTAURANTS WHERE nomRestaurant = 'Kebab du coin')
)
ORDER BY nb_kebab DESC;

--REQUETE 2 : Quels livreurs ont livré le client “André Martin" entre le 01/01/2001 et le 31/12/2001 ?

SELECT DISTINCT L.nomLivreur, L.prenomLivreur
FROM LIVREURS L JOIN COMMANDES Cmd ON L.idLivreur = Cmd.idLivreur JOIN CLIENTS C ON Cmd.idClient = C.idClient
WHERE C.nomClient = 'Martin' AND C.prenomClient = 'André' AND Cmd.dateCommande BETWEEN '2001-01-01' AND '2001-12-31';

SELECT nomLivreur, prenomLivreur
FROM LIVREURS L
WHERE EXISTS (
            SELECT 1 FROM COMMANDES Cmd JOIN CLIENTS C ON Cmd.idClient = C.idClient
            WHERE Cmd.idLivreur = L.idLivreur AND C.nomClient = 'Martin' AND C.prenomClient = 'André' AND Cmd.dateCommande BETWEEN '2001-01-01' AND '2001-12-31'
);

SELECT DISTINCT L.nomLivreur, L.prenomLivreur
FROM LIVREURS L, COMMANDES Cmd, CLIENTS C
WHERE L.idLivreur = Cmd.idLivreur AND Cmd.idClient = C.idClient AND C.nomClient = 'Martin' AND C.prenomClient = 'André' AND Cmd.dateCommande >= '2001-01-01' AND Cmd.dateCommande <= '2001-12-31';

--REQUETE 3 : Trouver le restaurant ayant généré le plus gros chiffre d'affaires (Prix unitaire * Quantité).

SELECT R.nomRestaurant, SUM(P.prix * C.qte) AS total_revenu
FROM RESTAURANTS R JOIN PLATS P ON R.idRestaurant = P.idRestaurant JOIN COMMANDES C ON C.idRestaurant = R.idRestaurant AND C.plat = P.plat
GROUP BY R.idRestaurant, R.nomRestaurant
ORDER BY total_revenu DESC
LIMIT 1;

WITH ChiffreAffaires AS (
	SELECT C.idRestaurant, SUM(P.prix * C.qte) as CA
FROM COMMANDES C JOIN PLATS P ON C.idRestaurant = P.idRestaurant AND C.plat = P.plat
	GROUP BY C.idRestaurant
)
SELECT R.nomRestaurant, CA
FROM RESTAURANTS R JOIN ChiffreAffaires ON R.idRestaurant = ChiffreAffaires.idRestaurant
ORDER BY CA DESC
LIMIT 1;

SELECT nomRestaurant, total_revenu
FROM RESTAURANTS r JOIN (
	SELECT c.idRestaurant, SUM(p.prix * c.qte) AS total_revenu
FROM COMMANDES c JOIN PLATS p ON c.idRestaurant = p.idRestaurant AND c.plat = p.plat
	GROUP BY c.idRestaurant
) x ON x.idRestaurant = r.idRestaurant
ORDER BY total_revenu DESC
LIMIT 1;

--REQUETE 4 : Clients ayant commandé au moins 3 fois le même plat "Kebab" avant 2023.

SELECT C.nomClient
FROM CLIENTS C JOIN COMMANDES Cmd ON C.idClient = Cmd.idClient
WHERE Cmd.plat = 'Kebab' AND EXTRACT(YEAR FROM Cmd.dateCommande) < 2023
GROUP BY C.idClient, C.nomClient
HAVING SUM(Cmd.qte) >= 3;

SELECT C.nomClient
FROM CLIENTS C LEFT JOIN COMMANDES Cmd ON C.idClient = Cmd.idClient AND Cmd.plat = 'Kebab' AND EXTRACT(YEAR FROM Cmd.dateCommande) < 2023
GROUP BY C.idClient, C.nomClient
HAVING SUM(Cmd.qte) >= 3;

SELECT nomClient
FROM CLIENTS
WHERE idClient IN (
	SELECT idClient
	FROM COMMANDES
	WHERE plat = 'Kebab' AND EXTRACT(YEAR FROM dateCommande) < 2023
	GROUP BY idClient
	HAVING SUM(qte) >= 3
);

--REQUETE 5 : Classement des livreurs intervenant le plus souvent à une adresse précise.

SELECT  L.idLivreur,L.nomLivreur, COUNT(*) AS nb_livraisons
FROM LIVREURS  L JOIN COMMANDES C ON L.idLivreur = C.idLivreur JOIN CLIENTS Cl ON C.idClient = Cl.idClient
WHERE Cl.adresseClient = '5 Rue des papillons'
GROUP BY L.idLivreur, L.nomLivreur
ORDER BY nb_livraisons DESC;

SELECT nomLivreur, COUNT(*) AS nb_livraisons
FROM LIVREURS NATURAL JOIN COMMANDES NATURAL JOIN CLIENTS
WHERE adresseClient = '5 Rue des papillons'
GROUP BY idLivreur, nomLivreur
ORDER BY nb_livraisons DESC;

SELECT   L.nomLivreur,
	(SELECT COUNT(*)
FROM COMMANDES C JOIN CLIENTS Cl ON C.idClient = Cl.idClient
WHERE C.idLivreur = L.idLivreur AND Cl.adresseClient = '5 Rue des papillons') as nb_livraisons
FROM LIVREURS L
ORDER BY nb_livraisons DESC;
