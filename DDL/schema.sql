-- Eliminación previa respetando dependencias
DROP TABLE IF EXISTS cobertura;
DROP TABLE IF EXISTS presupuesto;
DROP TABLE IF EXISTS vigencia;
DROP TABLE IF EXISTS nivel_educativo;
DROP TABLE IF EXISTS periodo_presidencial;

-- Dimensión: periodo presidencial (rango asignado para el análisis)
CREATE TABLE periodo_presidencial (
    id_periodo INT PRIMARY KEY,
    presidente VARCHAR(80) NOT NULL,
    anio_inicio INT NOT NULL,
    anio_fin INT NOT NULL
) ENGINE = InnoDB;

-- Dimensión: nivel educativo
CREATE TABLE nivel_educativo (
    id_nivel INT PRIMARY KEY,
    nombre VARCHAR(40) NOT NULL UNIQUE,
    orden INT NOT NULL
) ENGINE = InnoDB;

-- Eje temporal: vigencia fiscal con contexto macroeconómico
CREATE TABLE vigencia (
    anio INT PRIMARY KEY,
    id_periodo INT NOT NULL,
    pib_bcop DECIMAL(10,2) NOT NULL,      -- PIB corriente, billones COP
    deflactor_pib DECIMAL(7,2) NOT NULL,  -- índice base 2015 = 100
    poblacion INT NOT NULL,               -- habitantes
    CONSTRAINT fk_vig_periodo FOREIGN KEY (id_periodo)
        REFERENCES periodo_presidencial (id_periodo)
) ENGINE = InnoDB;

-- Hecho: presupuesto del sector educación (billones COP)
CREATE TABLE presupuesto (
    anio INT PRIMARY KEY,
    aprop_inicial_bcop DECIMAL(10,2) NOT NULL,
    aprop_definitiva_bcop DECIMAL(10,2) NOT NULL,
    ejecucion_bcop DECIMAL(10,2) NULL,    -- NULL si la vigencia está en curso
    CONSTRAINT fk_pre_vig FOREIGN KEY (anio)
        REFERENCES vigencia (anio)
) ENGINE = InnoDB;

-- Hecho: cobertura por año y nivel
CREATE TABLE cobertura (
    id_cobertura INT PRIMARY KEY AUTO_INCREMENT,
    anio INT NOT NULL,
    id_nivel INT NOT NULL,
    matricula INT NOT NULL,
    cob_bruta_pct DECIMAL(6,2) NULL,
    cob_neta_pct DECIMAL(6,2) NULL,
    desercion_pct DECIMAL(5,2) NULL,
    CONSTRAINT uq_anio_nivel UNIQUE (anio, id_nivel),
    CONSTRAINT fk_cob_vig FOREIGN KEY (anio)
        REFERENCES vigencia (anio),
    CONSTRAINT fk_cob_nivel FOREIGN KEY (id_nivel)
        REFERENCES nivel_educativo (id_nivel)
) ENGINE = InnoDB;