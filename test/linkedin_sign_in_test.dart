import 'dart:math';

import 'package:ajiriwa/features/auth/data/linkedin_sign_in.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the challenge is the SHA-256 of the verifier, as the server computes it (RFC 7636 test vector)', () {
    expect(
      LinkedInSignIn.challengeFor('dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk'),
      'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
    );
  });

  test('a verifier is 43 URL-safe characters and never repeats', () {
    final a = LinkedInSignIn.newVerifier();
    final b = LinkedInSignIn.newVerifier();

    expect(a, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
    expect(a, isNot(b));
    expect(LinkedInSignIn.newVerifier(Random(1)), LinkedInSignIn.newVerifier(Random(1)), reason: 'only because the generator is seeded here');
  });

  test('the browser starts at the website with only the challenge, never the verifier', () {
    const verifier = 'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk';
    final uri = LinkedInSignIn.startUri(verifier);

    expect(uri.host, 'www.ajiriwa.net');
    expect(uri.path, '/auth/mobile/linkedin');
    expect(uri.queryParameters, {'challenge': 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM'});
    expect(uri.toString(), isNot(contains(verifier)));
  });

  group('what comes back in the link', () {
    test('a code is a success', () {
      final result = LinkedInSignIn.parseCallback(Uri.parse('net.ajiriwa.app://auth?code=abc123'));
      expect(result.ok, isTrue);
      expect(result.code, 'abc123');
    });

    test('cancelling, candidates only, and anything else are told apart', () {
      expect(LinkedInSignIn.parseCallback(Uri.parse('net.ajiriwa.app://auth?error=cancelled')).failure, LinkedInFailure.cancelled);
      expect(LinkedInSignIn.parseCallback(Uri.parse('net.ajiriwa.app://auth?error=candidates_only')).failure, LinkedInFailure.candidatesOnly);
      expect(LinkedInSignIn.parseCallback(Uri.parse('net.ajiriwa.app://auth?error=failed')).failure, LinkedInFailure.failed);
      expect(LinkedInSignIn.parseCallback(Uri.parse('net.ajiriwa.app://auth?error=whatever')).failure, LinkedInFailure.failed);
    });

    test('a link with no code and no error, or an empty code, is a failure, not a success', () {
      expect(LinkedInSignIn.parseCallback(Uri.parse('net.ajiriwa.app://auth')).ok, isFalse);
      expect(LinkedInSignIn.parseCallback(Uri.parse('net.ajiriwa.app://auth?code=')).ok, isFalse);
    });

    test('an error wins over a code', () {
      expect(LinkedInSignIn.parseCallback(Uri.parse('net.ajiriwa.app://auth?code=abc&error=failed')).ok, isFalse);
    });
  });
}
