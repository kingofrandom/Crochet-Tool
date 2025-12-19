import 'package:crochet_tool/core/supabase/supabase.dart';
import 'package:crochet_tool/data/services/ravelry_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ravelry_provider.g.dart';

@riverpod
RavelryService ravelryService(RavelryServiceRef ref) {
  return RavelryService(supabase);
}

