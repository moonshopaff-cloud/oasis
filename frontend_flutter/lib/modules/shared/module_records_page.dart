import 'package:flutter/material.dart';
import 'package:oasis/modules/module_demo_data.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ModuleRecordsPage extends StatefulWidget {
  const ModuleRecordsPage({
    super.key,
    required this.title,
    required this.moduleKey,
    required this.functionName,
  });

  final String title;
  final String moduleKey;
  final String functionName;

  @override
  State<ModuleRecordsPage> createState() => _ModuleRecordsPageState();
}

class _ModuleRecordsPageState extends State<ModuleRecordsPage> {
  List<dynamic> rows = const [];
  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    final client = SupabaseService.clientOrNull;
    if (client == null) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      setState(() {
        rows = ModuleDemoData.rowsFor(widget.moduleKey);
        loading = false;
      });
      return;
    }

    try {
      final response = await client.functions.invoke(
        widget.functionName,
        method: HttpMethod.get,
      );
      setState(() {
        rows = (response.data as List?)?.toList() ?? const [];
      });
    } catch (error) {
      setState(() {
        errorMessage = error.toString();
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> _addSample() async {
    final client = SupabaseService.clientOrNull;
    if (client == null) {
      setState(() {
        rows = [
          ...ModuleDemoData.rowsFor(widget.moduleKey),
          {
            'id':
                '${widget.moduleKey}_${DateTime.now().millisecondsSinceEpoch}',
            'data': {
              'module': widget.moduleKey,
              'generated_at': DateTime.now().toIso8601String(),
              'note': 'Demo entry - configure Supabase to persist real data.',
            },
          },
        ];
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mode demo : entree simulee.')),
        );
      }
      return;
    }

    try {
      await client.functions.invoke(
        widget.functionName,
        body: {
          'data': {'sample': true, 'at': DateTime.now().toIso8601String()},
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entree ajoutee')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $error')),
      );
    }
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text('Erreur: $errorMessage'))
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final rawRow = rows[index];
                    final row = rawRow is Map<String, dynamic>
                        ? rawRow
                        : Map<String, dynamic>.from(rawRow as Map);
                    return ListTile(
                      leading: const Icon(Icons.data_object),
                      title: Text(row['id']?.toString() ?? ''),
                      subtitle: Text(row['data']?.toString() ?? '{}'),
                    );
                  },
                  separatorBuilder: (_, __) => const Divider(height: 1),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addSample,
        child: const Icon(Icons.add),
      ),
    );
  }
}
