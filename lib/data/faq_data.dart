class FaqItem {
  final String question;
  final String answer;
  final List<String> keywords; // mots-clés pour la recherche

  const FaqItem({
    required this.question,
    required this.answer,
    this.keywords = const [],
  });
}

class FaqCategory {
  final String name;
  final List<FaqItem> items;
  const FaqCategory(this.name, this.items);
}

const faqCategories = <FaqCategory>[
  FaqCategory('Informatique', [
    FaqItem(
      question: 'Comment réinitialiser mon mot de passe ?',
      answer:
          "Sur l'écran de connexion, appuyez sur « Mot de passe oublié ? », saisissez votre e-mail puis validez. "
          "Vous recevez un lien de réinitialisation (pensez à vérifier vos courriers indésirables). "
          "Le lien expire au bout d'environ une heure.",
      keywords: ['mdp', 'oublie', 'password', 'reinitialiser', 'perdu'],
    ),
    FaqItem(
      question: 'Pourquoi je ne peux pas me connecter ?',
      answer:
          "Vérifiez d'abord votre e-mail et votre mot de passe (attention aux majuscules). "
          "Assurez-vous d'avoir une connexion internet stable. "
          "Si le problème persiste, réinitialisez votre mot de passe ou créez un ticket en précisant le message d'erreur affiché.",
      keywords: ['connexion', 'login', 'erreur', 'bloque', 'identifiants'],
    ),
    FaqItem(
      question: 'Comment accéder à ma plateforme ?',
      answer:
          "Connectez-vous avec l'adresse e-mail et le mot de passe fournis par votre établissement. "
          "Si vous n'avez pas encore reçu vos identifiants, créez un ticket dans la catégorie « Accès / Compte ».",
      keywords: ['plateforme', 'espace', 'etudiant', 'acces', 'compte'],
    ),
    FaqItem(
      question: 'Problème avec le certificat numérique ?',
      answer:
          "Vérifiez que la date et l'heure de votre appareil sont correctes, puis redémarrez l'application. "
          "Si l'erreur de certificat continue, envoyez-nous une capture d'écran via un nouveau ticket (catégorie « Technique »).",
      keywords: ['certificat', 'ssl', 'securite', 'https', 'technique'],
    ),
  ]),
  FaqCategory('Scolarité', [
    FaqItem(
      question: "Comment obtenir une attestation de scolarité ?",
      answer:
          "Créez un ticket dans la catégorie « Scolarité » en précisant « Demande d'attestation de scolarité » "
          "ainsi que votre filière et votre année. Le service concerné vous répondra dans le ticket.",
      keywords: ['attestation', 'certificat', 'scolarite', 'inscription'],
    ),
    FaqItem(
      question: 'Où consulter mon emploi du temps ?',
      answer:
          "L'emploi du temps est disponible sur votre plateforme étudiante, rubrique « Planning ». "
          "En cas d'erreur ou d'absence de cours, signalez-le par un ticket.",
      keywords: ['emploi', 'temps', 'planning', 'cours', 'horaire'],
    ),
    FaqItem(
      question: 'Comment consulter mes notes ?',
      answer:
          "Vos notes sont publiées sur votre plateforme étudiante après validation par l'administration. "
          "Si une note vous semble incorrecte, ouvrez un ticket avec la matière concernée.",
      keywords: ['notes', 'resultats', 'releve', 'examen', 'moyenne'],
    ),
  ]),
  FaqCategory('Administratif', [
    FaqItem(
      question: 'Comment mettre à jour mes informations personnelles ?',
      answer:
          "Pour modifier votre nom, votre téléphone ou votre adresse, créez un ticket « Administratif » "
          "avec les nouvelles informations. Un justificatif peut être demandé : joignez-le au ticket.",
      keywords: ['informations', 'personnelles', 'adresse', 'telephone', 'profil'],
    ),
    FaqItem(
      question: 'Comment demander un relevé de notes ?',
      answer:
          "Faites votre demande par ticket en précisant l'année universitaire concernée. "
          "Le document vous sera transmis par l'administration via la discussion du ticket.",
      keywords: ['releve', 'notes', 'document', 'demande'],
    ),
    FaqItem(
      question: "Quels sont les horaires de l'administration ?",
      answer:
          "Les horaires sont affichés à l'accueil de votre établissement et sur son site officiel. "
          "Pour une question urgente, le plus rapide reste de créer un ticket.",
      keywords: ['horaires', 'ouverture', 'bureau', 'accueil'],
    ),
  ]),
  FaqCategory('Paiement', [
    FaqItem(
      question: 'Comment payer mes frais de scolarité ?',
      answer:
          "Le paiement s'effectue selon les modalités communiquées par le service financier de votre établissement "
          "(virement, chèque ou guichet). Pour toute difficulté, ouvrez un ticket « Paiement ».",
      keywords: ['paiement', 'payer', 'frais', 'scolarite', 'tarif', 'argent'],
    ),
    FaqItem(
      question: 'Comment obtenir un reçu de paiement ?',
      answer:
          "Demandez votre reçu par ticket en indiquant la date et le montant du paiement. "
          "Joignez la preuve de paiement (capture ou PDF) pour accélérer le traitement.",
      keywords: ['recu', 'facture', 'justificatif', 'paiement'],
    ),
  ]),
  FaqCategory('Autre', [
    FaqItem(
      question: 'Comment contacter le support ?',
      answer:
          "Créez un ticket depuis l'onglet « Accueil » (bouton « Nouveau ticket »). "
          "Notre équipe vous répond dans la discussion du ticket et vous êtes notifié à chaque réponse.",
      keywords: ['contact', 'support', 'aide', 'joindre', 'assistance'],
    ),
    FaqItem(
      question: "Comment suivre l'avancement de mon ticket ?",
      answer:
          "Ouvrez l'onglet « Mes tickets » : chaque ticket affiche son statut (Nouveau, En cours, Résolu, Fermé). "
          "Le détail du ticket contient l'historique complet et la discussion avec le support.",
      keywords: ['suivi', 'statut', 'ticket', 'avancement', 'etat'],
    ),
  ]),
];