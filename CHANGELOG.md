# Changelog

## [0.7.3](https://github.com/skiftle/apiwork/compare/apiwork/v0.7.2...apiwork/v0.7.3) (2026-12-26)


### Bug Fixes

* coerce the values of a discriminated union ([44c7550](https://github.com/skiftle/apiwork/commit/44c75503f7c5ef8f10348cfbf2e7b77cb032c74a))
* create a nested record with the given id ([17ba9b5](https://github.com/skiftle/apiwork/commit/17ba9b524246bc6788ae5307e86f4b24ac626c40))
* export the description and deprecation of a type reference in OpenAPI ([3b3755e](https://github.com/skiftle/apiwork/commit/3b3755e346fbd50dc2fb16921c4fae8ec603e854))
* export the registered name of an enum or type reference ([7245f0f](https://github.com/skiftle/apiwork/commit/7245f0fe2d2cea6fc70a884e5da656aa4e522b2e))
* expose a hash as-is ([ea4ca78](https://github.com/skiftle/apiwork/commit/ea4ca7806c0de87ffb57cf525de5c7911a2bcc5d))
* keep an OP key outside a nested association ([8a2eccb](https://github.com/skiftle/apiwork/commit/8a2eccbd57f5df762077d35495db7ae5669c11a6))
* keep the key order of the request in the validated params ([11b2b90](https://github.com/skiftle/apiwork/commit/11b2b905401d1c99671e7a555f81f1223ec988b5))
* reference a union type by name ([0f20823](https://github.com/skiftle/apiwork/commit/0f20823808e4edf005a1d0164834f58f3c2e7911))
* require a representation for an association ([fe912a9](https://github.com/skiftle/apiwork/commit/fe912a923d9135b2ab3a61785767dd8dfb247b81))
* serialize a polymorphic association ([c7875de](https://github.com/skiftle/apiwork/commit/c7875de49c23451e06276215b0a740db277210a3))

## [0.7.2](https://github.com/skiftle/apiwork/compare/apiwork/v0.7.1...apiwork/v0.7.2) (2026-12-05)


### Bug Fixes

* keep an explicit null in the validated params ([c99c539](https://github.com/skiftle/apiwork/commit/c99c539af8adfae7d7e6d367bd9602a9c7ea30a3))
* load STI subclass representations when an inheritance lists them ([91cf96b](https://github.com/skiftle/apiwork/commit/91cf96b0053c90fe7fb3f23f61cf6c7bcac60797))
* reject null for a nested association ([484fb74](https://github.com/skiftle/apiwork/commit/484fb74fe29c8b8444c53a70d4dd474240bcc3af))
* report domain errors for a no content action ([eb69d58](https://github.com/skiftle/apiwork/commit/eb69d58697616965b6a86075869113c1084a7011))

## [0.7.1](https://github.com/skiftle/apiwork/compare/apiwork/v0.7.0...apiwork/v0.7.1) (2026-08-07)


### Features

* make a default imply optional ([40372cb](https://github.com/skiftle/apiwork/commit/40372cb64baa013e9db5f467685ed51f7ea6f55b))


### Bug Fixes

* apply falsy defaults ([fc2f3e9](https://github.com/skiftle/apiwork/commit/fc2f3e9d6b1924acb6f39aeff779fcb7d6461a49))

## [0.7.0](https://github.com/skiftle/apiwork/compare/apiwork/v0.6.1...apiwork/v0.7.0) (2026-04-17)


### ⚠ BREAKING CHANGES

* auto-detect attribute defaults from DB columns
* distinguish unset from explicit nil default
* remove builder generation from exports

### Features

* add :apiwork export format ([740830c](https://github.com/skiftle/apiwork/commit/740830cb74eda661e8b7e1287e4c684ae4c0f7c4))
* add scope to resource introspection ([017d40d](https://github.com/skiftle/apiwork/commit/017d40d7af3eeb0835dd06d5ed050bddaa691b4f))
* add scope to type and enum introspection ([883757e](https://github.com/skiftle/apiwork/commit/883757e675b643be12243cd73cd4c74999252fe3))
* auto-detect attribute defaults from DB columns ([19a5524](https://github.com/skiftle/apiwork/commit/19a55249a15bb8538a798b86cbe0dc2cc556bc1b))
* auto-detect column bounds for integer, decimal, and string attributes ([8be59c6](https://github.com/skiftle/apiwork/commit/8be59c657cdda8874e861b8ab2da000cfb4727a4))
* distinguish unset from explicit nil default ([49123f8](https://github.com/skiftle/apiwork/commit/49123f8a1a80e1a9c6d5e2f6c290f0788df3fede))
* generate .default() in OpenAPI for fields with default ([aeaaa11](https://github.com/skiftle/apiwork/commit/aeaaa11b8ec874554a792c2d341abb2268bbe50b))
* generate .default() in Zod export for fields with defaults ([6e1de99](https://github.com/skiftle/apiwork/commit/6e1de9977ed10dd37d20b4d9d72c83d120ade048))


### Bug Fixes

* mark defaulted fields as required in TypeScript output ([e7de202](https://github.com/skiftle/apiwork/commit/e7de202673327d71f619601bdf65c0dd8b9e6475))
* preserve integer segments in issue paths ([fc59ef5](https://github.com/skiftle/apiwork/commit/fc59ef51d6c2e2b7cce0b17ea1b7237b296cdabe))
* replace spread with explicit property assignment in builders ([e1f83bd](https://github.com/skiftle/apiwork/commit/e1f83bdb1974561a5311973f7c1fe49b463ccccf))
* respect empty flag when auto-detecting null default ([44ea2ff](https://github.com/skiftle/apiwork/commit/44ea2ffcbea2c7db5e9617dd848a018862880c4c))
* transform issue paths and pointers via key_format ([de1af81](https://github.com/skiftle/apiwork/commit/de1af810cd9472d0e83eccf0e6c31ecdcaa792b4))


### Code Refactoring

* remove builder generation from exports ([d3646b1](https://github.com/skiftle/apiwork/commit/d3646b100b39fb73208a2eac0fb0ac812a3721bc))

## [0.6.1](https://github.com/skiftle/apiwork/compare/apiwork/v0.6.0...apiwork/v0.6.1) (2026-04-04)


### Features

* add write_only attribute option ([02c6898](https://github.com/skiftle/apiwork/commit/02c6898279203224e23a5d93603fc7ce6f510bd4))

## [0.6.0](https://github.com/skiftle/apiwork/compare/apiwork/v0.5.0...apiwork/v0.6.0) (2026-03-31)


### ⚠ BREAKING CHANGES

* rename error types to error_issue and error_layer

### Features

* auto-serialize domain objects in expose responses ([920f0dc](https://github.com/skiftle/apiwork/commit/920f0dcab41eacfb74d564f502fec74f827f558d))


### Bug Fixes

* compare enum values as strings in response validator ([0b08fba](https://github.com/skiftle/apiwork/commit/0b08fbaa38e37ef54633def265c2d420a22e77b4))
* expose min/max options on array params ([8a342e5](https://github.com/skiftle/apiwork/commit/8a342e53c912668ae88719576f554ecc653ae915))
* preserve native types in expose serialization ([409f206](https://github.com/skiftle/apiwork/commit/409f206e641820ef98533be2c8a4a82923bac88d))
* rename error types to error_issue and error_layer ([46ad454](https://github.com/skiftle/apiwork/commit/46ad45473acc828032c2d51e58139434425269d8))
* symbolize keys in contract-only expose responses ([d9589d7](https://github.com/skiftle/apiwork/commit/d9589d758522c431a0ee031a2e53b6489e71a1d7))
* update vulnerable dependencies ([7152c58](https://github.com/skiftle/apiwork/commit/7152c58894090b31cd61dc1264e4eb498289dc76))

## [0.5.0](https://github.com/skiftle/apiwork/compare/apiwork/v0.4.0...apiwork/v0.5.0) (2026-03-23)


### ⚠ BREAKING CHANGES

* make OP required in nested payload discriminated union
* move default and example to concrete param types

### Features

* add builders option to TypeScript, Zod, and Sorbus exports ([91f1c11](https://github.com/skiftle/apiwork/commit/91f1c119accbdbb6493b5b6b05e2f1ec584a6071))
* add object() and union() type definitions to representations ([105ce8c](https://github.com/skiftle/apiwork/commit/105ce8c6a6e0631f2cb5764579740e4e0a40808c))
* add record param type for key-value maps with typed values ([e2339f3](https://github.com/skiftle/apiwork/commit/e2339f37ef358809f89188dd9fafbdc7ccf994c3))
* add unknown as a param type ([46e4765](https://github.com/skiftle/apiwork/commit/46e47652c132e8ebd389a4ca859b2bb89899c108))
* move default and example to concrete param types ([f20e082](https://github.com/skiftle/apiwork/commit/f20e0821a7378eca839a663d0c876bf6648e51ab))
* support union types inside array elements ([2f0d05e](https://github.com/skiftle/apiwork/commit/2f0d05e65e59bf611d46efbcea84ef9284e435b5))
* treat boolean options without arguments as setter to true ([392112d](https://github.com/skiftle/apiwork/commit/392112dcd05279ec6aef7c44ca71ffb4c16dc971))


### Bug Fixes

* add boolean type validation to configuration options ([a5940fe](https://github.com/skiftle/apiwork/commit/a5940fec08fe8462181a5c190d5b4f2181f06ddd))
* allow referencing types named after DSL keywords in union variants ([be526bb](https://github.com/skiftle/apiwork/commit/be526bbf23e95bdb0b536ce094d665dd1b76951d))
* boolean export options ignoring default false ([0098b76](https://github.com/skiftle/apiwork/commit/0098b769091981a35ff582556cff87ccd30dfb2e))
* broken union type and kebab-case playground examples ([a8202cd](https://github.com/skiftle/apiwork/commit/a8202cd4383265ba9cfdcd66d892e93d05379af0))
* make OP required in nested payload discriminated union ([04f2c86](https://github.com/skiftle/apiwork/commit/04f2c8666ce609e65719dfa0f6b970dc37be3d8a))
* omit ErrorSchema from sorbus contract when no raises are declared ([df06c22](https://github.com/skiftle/apiwork/commit/df06c2230857fd791c23aa7fb19dddee880f5128))
* preserve ALL-CAPS keys in response key transformation and extract key transform methods ([1e813c9](https://github.com/skiftle/apiwork/commit/1e813c9c6d475f05631c59be3b7020958f171aa2))
* preserve path segments in sorbus export transform_path ([8768597](https://github.com/skiftle/apiwork/commit/8768597dc81c8992576a99dfdd7eacc68d4a3b83))
* produce complete param hashes for of-elements in introspection dump ([99b7ec4](https://github.com/skiftle/apiwork/commit/99b7ec43e8a47fa2e8e9746fcb8498c53bbc36e9))
* resolve :id from resource path segment in playground scenario runner ([10328d7](https://github.com/skiftle/apiwork/commit/10328d74c2aaa007036ff6978b93360e73c1532d))
* return null body for no_content responses in introspection ([5f8845b](https://github.com/skiftle/apiwork/commit/5f8845b90afaf91f2c94fb512984763c0d0f11bc))
* select hub node as cycle breaker and iterate until all cycles resolved ([c66bfb2](https://github.com/skiftle/apiwork/commit/c66bfb28fbc362b7de622ab40792e85276748ef4))
* skip primitive types when resolving type references in introspection dump ([0970b5b](https://github.com/skiftle/apiwork/commit/0970b5b2d31b4c765955134fcb0501ea7c7e8eb8))
* use custom_type to resolve type references in introspection ([41d1c5b](https://github.com/skiftle/apiwork/commit/41d1c5be74840b6bb9c1d2da5412dbb6cce79aed))
* use type definition scope for enum resolution during type expansion ([70fbdbf](https://github.com/skiftle/apiwork/commit/70fbdbf7932ffb5aebc913274ded6b1aabfe2023))

## [0.4.0](https://github.com/skiftle/apiwork/compare/apiwork/v0.3.1...apiwork/v0.4.0) (2026-03-09)


### ⚠ BREAKING CHANGES

* add locales DSL for declaring supported API locales

### Features

* add :text string format for multiline text hints ([4c6cf17](https://github.com/skiftle/apiwork/commit/4c6cf1736049eedeb27dec23d3c528e5073f874e))
* add fingerprint to API for stable client-side identification ([dc581aa](https://github.com/skiftle/apiwork/commit/dc581aa1e2d4550b75811cdd792f64df7dd5c599))
* add locales DSL for declaring supported API locales ([2286a69](https://github.com/skiftle/apiwork/commit/2286a69c6e8bc718dafe916d3bddb332624553ac))


### Bug Fixes

* accept empty objects and arrays for required fields in validation ([e21b938](https://github.com/skiftle/apiwork/commit/e21b938cdf3bdf6650a5c0c828a3cc1f07d965a5))
* coerce primitive union variants for filter shorthand ([a2ae2d5](https://github.com/skiftle/apiwork/commit/a2ae2d5ee69b382c2cb8c14dd5fed181bc4b385b))
* include parent path segments in introspection resource paths ([3e8f977](https://github.com/skiftle/apiwork/commit/3e8f977e49a9efedeeeb10c8c5fc79723ae1e641))
* merge representation fields into any contract-defined types ([9c8b79f](https://github.com/skiftle/apiwork/commit/9c8b79f449bf252eb823d4466a21a4cb5a9eb2bf))
* promote deeper-path errors in union validation ([0c91493](https://github.com/skiftle/apiwork/commit/0c914936283c184148955ce764862a9c4d7eaaa0))
* remove redundant default? predicate from introspection params ([179f22e](https://github.com/skiftle/apiwork/commit/179f22e3634f074bcda3188b34814367b3abdecd))
* skip empty payload types for read-only representations ([48a114d](https://github.com/skiftle/apiwork/commit/48a114d05670b8c050359b28dda331b185c2fca4))
* use "object" instead of "hash" in union type error meta ([6ce9f27](https://github.com/skiftle/apiwork/commit/6ce9f27708a7ff0e141379e9e28ff90289207ffa))

## [0.3.1](https://github.com/skiftle/apiwork/compare/apiwork/v0.3.0...apiwork/v0.3.1) (2026-03-04)


### Bug Fixes

* generate correct introspection paths for singular resources ([1034545](https://github.com/skiftle/apiwork/commit/10345455c735417b7de46add9445beef4cb1b781))
* use resource param option in introspection action paths ([491dd24](https://github.com/skiftle/apiwork/commit/491dd24955ecd4162dd2ff5554ec31c3d6bab04c))

## [0.3.0](https://github.com/skiftle/apiwork/compare/apiwork/v0.2.0...apiwork/v0.3.0) (2026-02-27)


### ⚠ BREAKING CHANGES

* remove redundant :error_response_body type
* remove per-action types from type registry
* use plural resource names for per-action types and add request/response wrappers

### Features

* add description to request for OpenAPI exports ([c5685e1](https://github.com/skiftle/apiwork/commit/c5685e142df38c34d82f50921eb4b7c131175e39))
* add description to response for OpenAPI exports ([0df5b82](https://github.com/skiftle/apiwork/commit/0df5b8277bf2e582d6b7c6b17559b96daea890f9))
* add Sorbus export for typed client contracts ([b284cb7](https://github.com/skiftle/apiwork/commit/b284cb7af863e5ac975e0fe53bf6ee7f218ab949))
* expose per-action schema builders for external composition ([530a5d3](https://github.com/skiftle/apiwork/commit/530a5d3c0a3bbfc21286cefa9573f78b3a29c94d))
* remove per-action types from type registry ([ff8d042](https://github.com/skiftle/apiwork/commit/ff8d0420fe168ef5aab9af972ec50c81123b73b0))
* remove redundant :error_response_body type ([3f715cb](https://github.com/skiftle/apiwork/commit/3f715cbe58c30613ba1f412ee4d93274e9355e1a))
* use plural resource names for per-action types and add request/response wrappers ([acde604](https://github.com/skiftle/apiwork/commit/acde60498637dad618a3a922b212ecb9daaff8ea))

## [0.2.0](https://github.com/skiftle/apiwork/compare/apiwork/v0.1.2...apiwork/v0.2.0) (2026-02-26)


### ⚠ BREAKING CHANGES

* replace result_wrapper with symmetric per-action types

### Features

* replace result_wrapper with symmetric per-action types ([a9da6dc](https://github.com/skiftle/apiwork/commit/a9da6dc8e5f69a54552c9a83c5e07b0c02208a32))


### Bug Fixes

* avoid frozen lockfile for playground in CI ([d49da1c](https://github.com/skiftle/apiwork/commit/d49da1c38a7a27236b0e467688f827471be9a2ca))

## [0.1.2](https://github.com/skiftle/apiwork/compare/apiwork/v0.1.1...apiwork/v0.1.2) (2026-02-24)


### Bug Fixes

* add custom domain for GitHub Pages ([a9b48db](https://github.com/skiftle/apiwork/commit/a9b48db83f72d1bae35a3aa0c2888d8860919e64))
* exclude playground vendor from VitePress build ([c691144](https://github.com/skiftle/apiwork/commit/c691144ce16c4a6218f00f06b3c04c74ffb417c9))
* generate reference index.md in ReferenceGenerator ([c1e164e](https://github.com/skiftle/apiwork/commit/c1e164e6d25f5666dd9c1f3a81ed86dcf1025d8a))
* keep playground public directory for docs generation ([97eac92](https://github.com/skiftle/apiwork/commit/97eac92c19b3ded6e9b34c338b74b269c47420e5))
* lazy-load yard in ReferenceGenerator ([ec72f9a](https://github.com/skiftle/apiwork/commit/ec72f9a10025d25e69ea11577587fd2177ca0f41))
* remove dummy app master key from repository ([078c7a3](https://github.com/skiftle/apiwork/commit/078c7a381be6f609482629bdc0d8171b1d53319d))
* use pnpm for docs build ([d8ca0ac](https://github.com/skiftle/apiwork/commit/d8ca0ac93c485b3fb4df669a266d5f62114d3197))

## [0.1.1](https://github.com/skiftle/apiwork/compare/apiwork-v0.1.0...apiwork/v0.1.1) (2026-02-24)


### Features

* initial release ([e633199](https://github.com/skiftle/apiwork/commit/e63319938b2cc35dd7350a39477d53dfb18b1f4b))
