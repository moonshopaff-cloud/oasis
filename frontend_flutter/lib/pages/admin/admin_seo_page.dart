import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

/// Page: Admin SEO - Gestion SEO globale
/// Route: /admin/seo
/// Vue d'ensemble et gestion des rapports SEO
class AdminSEOPage extends ConsumerStatefulWidget {
  const AdminSEOPage({super.key});

  @override
  ConsumerState<AdminSEOPage> createState() => _AdminSEOPageState();
}

class _AdminSEOPageState extends ConsumerState<AdminSEOPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin SEO - Agent Autonome'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            onPressed: () {
              // Lancer analyse SEO
            },
            tooltip: 'Analyse SEO',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Paramètres SEO
            },
            tooltip: 'Paramètres',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Vue d\'ensemble', icon: Icon(Icons.dashboard)),
            Tab(text: 'Pages', icon: Icon(Icons.web)),
            Tab(text: 'Mots-clés', icon: Icon(Icons.key)),
            Tab(text: 'Blog', icon: Icon(Icons.article)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _OverviewTab(),
          _PagesTab(),
          _KeywordsTab(),
          _BlogTab(),
        ],
      ),
    );
  }
}

// ============================================================================
// Onglet: Vue d'ensemble
// ============================================================================
class _OverviewTab extends ConsumerWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Scores globaux
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: const [
              _ScoreCard(
                title: 'Score Global',
                score: 82,
                color: Colors.blue,
                icon: Icons.trending_up,
              ),
              _ScoreCard(
                title: 'Visibilité',
                score: 78,
                color: Colors.green,
                icon: Icons.visibility,
              ),
              _ScoreCard(
                title: 'Technique',
                score: 91,
                color: Colors.purple,
                icon: Icons.settings,
              ),
              _ScoreCard(
                title: 'Contenu',
                score: 75,
                color: Colors.orange,
                icon: Icons.article,
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Évolution du score
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Évolution du score SEO',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 65),
                              FlSpot(1, 68),
                              FlSpot(2, 72),
                              FlSpot(3, 75),
                              FlSpot(4, 78),
                              FlSpot(5, 82),
                            ],
                            isCurved: true,
                            color: Colors.blue,
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.blue.withOpacity(0.1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Problèmes et recommandations
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red),
                            const SizedBox(width: 8),
                            Text(
                              'Problèmes détectés (8)',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const _IssueItem(
                          severity: 'high',
                          message: '12 pages sans meta description',
                        ),
                        const _IssueItem(
                          severity: 'medium',
                          message: 'Temps de chargement élevé (4.2s)',
                        ),
                        const _IssueItem(
                          severity: 'low',
                          message: '5 images sans attribut alt',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.lightbulb_outline,
                                color: Colors.orange),
                            const SizedBox(width: 8),
                            Text(
                              'Recommandations (5)',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const _RecommendationItem(
                          title: 'Optimiser les images',
                          description:
                              'Compresser 23 images pour améliorer le temps de chargement',
                        ),
                        const _RecommendationItem(
                          title: 'Ajouter du contenu',
                          description:
                              'Publier 2-3 articles par semaine pour améliorer l\'indexation',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Onglet: Pages
// ============================================================================
class _PagesTab extends ConsumerWidget {
  const _PagesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pages = [
      {
        'url': '/accueil',
        'title': 'Accueil - Oasis SaaS',
        'score': 92,
        'indexed': true,
        'mobile': true
      },
      {
        'url': '/fonctionnalites',
        'title': 'Fonctionnalités',
        'score': 85,
        'indexed': true,
        'mobile': true
      },
      {
        'url': '/tarifs',
        'title': 'Tarifs et Plans',
        'score': 78,
        'indexed': true,
        'mobile': true
      },
      {
        'url': '/blog',
        'title': 'Blog Oasis',
        'score': 88,
        'indexed': true,
        'mobile': true
      },
      {
        'url': '/contact',
        'title': 'Nous Contacter',
        'score': 65,
        'indexed': false,
        'mobile': true
      },
    ];

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher une page...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () {
                  // Ajouter une page
                },
                icon: const Icon(Icons.add),
                label: const Text('Nouvelle page'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: pages.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final page = pages[index];
              return _PageCard(
                url: page['url'] as String,
                title: page['title'] as String,
                score: page['score'] as int,
                indexed: page['indexed'] as bool,
                mobileFriendly: page['mobile'] as bool,
              );
            },
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// Onglet: Mots-clés
// ============================================================================
class _KeywordsTab extends ConsumerWidget {
  const _KeywordsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keywords = [
      {
        'keyword': 'logiciel gestion entreprise',
        'volume': 1200,
        'position': 8,
        'target': 5,
        'difficulty': 65
      },
      {
        'keyword': 'saas gestion PME',
        'volume': 800,
        'position': 12,
        'target': 10,
        'difficulty': 58
      },
      {
        'keyword': 'erp cloud',
        'volume': 2400,
        'position': 15,
        'target': 8,
        'difficulty': 78
      },
      {
        'keyword': 'facturation en ligne',
        'volume': 1500,
        'position': 6,
        'target': 3,
        'difficulty': 52
      },
    ];

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher un mot-clé...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () {
                  // Ajouter un mot-clé
                },
                icon: const Icon(Icons.add),
                label: const Text('Nouveau mot-clé'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: keywords.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final kw = keywords[index];
              return _KeywordCard(
                keyword: kw['keyword'] as String,
                searchVolume: kw['volume'] as int,
                currentPosition: kw['position'] as int,
                targetPosition: kw['target'] as int,
                difficulty: kw['difficulty'] as int,
              );
            },
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// Onglet: Blog
// ============================================================================
class _BlogTab extends ConsumerWidget {
  const _BlogTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Articles générés par l\'agent SEO',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  // Générer un article
                },
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Générer article'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: const [
              _BlogArticleCard(
                title: 'Les avantages du cloud computing pour les PME',
                excerpt:
                    'Découvrez comment le cloud peut transformer votre entreprise...',
                category: 'Actualités',
                status: 'published',
                views: 1245,
                seoScore: 92,
              ),
              SizedBox(height: 12),
              _BlogArticleCard(
                title: 'Guide complet de la facturation électronique',
                excerpt:
                    'Tout ce que vous devez savoir sur la facturation en ligne...',
                category: 'Guides',
                status: 'published',
                views: 856,
                seoScore: 88,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// Widgets
// ============================================================================

class _ScoreCard extends StatelessWidget {
  final String title;
  final int score;
  final Color color;
  final IconData icon;

  const _ScoreCard({
    required this.title,
    required this.score,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: 8),
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 120,
                height: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: score / 100,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                    Text(
                      '$score',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IssueItem extends StatelessWidget {
  final String severity;
  final String message;

  const _IssueItem({required this.severity, required this.message});

  @override
  Widget build(BuildContext context) {
    final color = severity == 'high'
        ? Colors.red
        : (severity == 'medium' ? Colors.orange : Colors.yellow);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
              child:
                  Text(message, style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}

class _RecommendationItem extends StatelessWidget {
  final String title;
  final String description;

  const _RecommendationItem({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(description, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _PageCard extends StatelessWidget {
  final String url;
  final String title;
  final int score;
  final bool indexed;
  final bool mobileFriendly;

  const _PageCard({
    required this.url,
    required this.title,
    required this.score,
    required this.indexed,
    required this.mobileFriendly,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: score >= 80
              ? Colors.green
              : (score >= 60 ? Colors.orange : Colors.red),
          child: Text('$score',
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ),
        title: Text(title),
        subtitle: Text(url),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (indexed)
              const Icon(Icons.check_circle, color: Colors.green, size: 20),
            if (mobileFriendly)
              const Icon(Icons.phone_android, color: Colors.blue, size: 20),
          ],
        ),
      ),
    );
  }
}

class _KeywordCard extends StatelessWidget {
  final String keyword;
  final int searchVolume;
  final int currentPosition;
  final int targetPosition;
  final int difficulty;

  const _KeywordCard({
    required this.keyword,
    required this.searchVolume,
    required this.currentPosition,
    required this.targetPosition,
    required this.difficulty,
  });

  @override
  Widget build(BuildContext context) {
    final isOnTarget = currentPosition <= targetPosition;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(keyword,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Volume: $searchVolume/mois',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Text('Position',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text('#$currentPosition',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Text('Cible', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text('#$targetPosition',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                ],
              ),
            ),
            Icon(
              isOnTarget ? Icons.check_circle : Icons.trending_up,
              color: isOnTarget ? Colors.green : Colors.orange,
            ),
          ],
        ),
      ),
    );
  }
}

class _BlogArticleCard extends StatelessWidget {
  final String title;
  final String excerpt;
  final String category;
  final String status;
  final int views;
  final int seoScore;

  const _BlogArticleCard({
    required this.title,
    required this.excerpt,
    required this.category,
    required this.status,
    required this.views,
    required this.seoScore,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                    label: Text(category),
                    backgroundColor: Colors.blue.withOpacity(0.1)),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'SEO: $seoScore',
                    style: const TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(excerpt, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.visibility, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('$views vues',
                    style: Theme.of(context).textTheme.bodySmall),
                const Spacer(),
                TextButton(
                  onPressed: () {},
                  child: const Text('Modifier'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
