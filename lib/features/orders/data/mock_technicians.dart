import '../domain/technician.dart';

/// Técnicos de ejemplo, los del simulador de CHAMBA.
const mockMarco = Technician(
  id: 'marco',
  name: 'Marco Quispe',
  initials: 'MQ',
  level: TechnicianLevel.pro,
  rating: '4.7',
  jobs: 89,
  trades: ['Gasfitería'],
  verifications: ['DNI verificado', 'CUL vigente'],
  metrics: [(label: 'Puntualidad', value: '93 %')],
);

const mockDaniel = Technician(
  id: 'daniel',
  name: 'Daniel Rojas',
  initials: 'DR',
  level: TechnicianLevel.base,
  rating: '5.0',
  jobs: 6,
  trades: ['Gasfitería'],
);

// El Figma solo dibuja el perfil completo de Jorge.
const mockJorge = Technician(
  id: 'jorge',
  name: 'Jorge Luna',
  initials: 'JL',
  level: TechnicianLevel.pro,
  rating: '4.9',
  jobs: 212,
  trades: ['Gasfitería', 'Electricidad'],
  district: 'Miraflores',
  about:
      'En CHAMBA desde marzo 2026 · examen de seguridad aprobado · '
      'sin contacto directo hasta que lo elijas',
  verifications: ['DNI verificado', 'CUL vigente'],
  metrics: [
    (label: 'Puntualidad', value: '97 %'),
    (label: 'Retrabajo', value: '1 %'),
    (label: 'Cancela', value: '0'),
    (label: 'Responde', value: '6 min'),
  ],
  inYourBuilding: (
    title: '2 trabajos en tu edificio',
    detail: 'Cambio de llave de paso · 7 nov · Fuga en montante · 29 oct',
  ),
  verifiedJobs: 6,
  works: [
    TechnicianWork(
      'Cambio de llave de paso',
      'Gasfitería',
      '7 nov · Miraflores',
    ),
    TechnicianWork('Fuga en montante', 'Gasfitería', '29 oct · Miraflores'),
    TechnicianWork('Instalación de terma', 'Gasfitería', '20 oct'),
  ],
  reviews: [
    TechnicianReview(
      5,
      'Residente · Los Pinos · 9 nov',
      '"Llegó a la hora, explicó qué iba a hacer y dejó todo limpio."',
      ['LIMPIO', 'PUNTUAL'],
    ),
    TechnicianReview(
      5,
      'Administradora Edifica · 2 nov',
      '"Diagnóstico correcto a la primera. Recomendado."',
      ['BUEN DIAGNÓSTICO'],
    ),
    TechnicianReview(
      4,
      'Residente · Jesús María · 22 oct',
      '"Buen trabajo, aunque llegó 15 min tarde."',
      ['EXPLICA BIEN'],
    ),
  ],
);

const mockRosa = Technician(
  id: 'rosa',
  name: 'Rosa Paredes',
  initials: 'RP',
  level: TechnicianLevel.pro,
  rating: '4.8',
  jobs: 140,
  trades: ['Limpieza'],
  verifications: ['DNI verificado', 'CUL vigente'],
  metrics: [(label: 'Puntualidad', value: '96 %')],
);

const mockLuis = Technician(
  id: 'luis',
  name: 'Luis Ccama',
  initials: 'LC',
  level: TechnicianLevel.pro,
  rating: '4.6',
  jobs: 64,
  trades: ['Cerrajería'],
  verifications: ['DNI verificado', 'CUL vigente'],
  metrics: [(label: 'Puntualidad', value: '90 %')],
);

// En el simulador sigue en revisión; aquí ya está aprobado para que Pintura
// tenga quien oferte.
const mockPablo = Technician(
  id: 'pablo',
  name: 'Pablo Huamán',
  initials: 'PH',
  level: TechnicianLevel.base,
  rating: '–',
  jobs: 0,
  trades: ['Pintura'],
  district: 'Breña',
  verifications: ['DNI verificado', 'CUL vigente'],
);
