# Changelog
All notable changes to this project will be documented in this file. See [conventional commits](https://www.conventionalcommits.org/) for commit guidelines.

- - -
## [1.2.2](https://github.com/sravioli/beacon.wz/compare/04ce993c1aa44d4f90bbc3b2c538189e8e62b1bc..1.2.2) - 2026-12-14
#### Bug Fixes
- (**stable**) offer the final release over an installed prerelease - ([774c73a](https://github.com/sravioli/beacon.wz/commit/774c73a3d6d6da4c66a5d5ee1746767bed6dd674)) - sravioli
- (**stable**) follow renamed repositories and their release pages - ([1c6947f](https://github.com/sravioli/beacon.wz/commit/1c6947fa9b3e7101b400c830489c0b10d8cb9913)) - sravioli
- keep a found update when the second git call fails - ([10d91d4](https://github.com/sravioli/beacon.wz/commit/10d91d41cd809814d8b10879a890c96fcc88f51b)) - sravioli
#### Continuous Integration
- pin release actions to commit SHAs - ([0959438](https://github.com/sravioli/beacon.wz/commit/09594385bd54e60a2c63272cb13e2c4f910709d0)) - sravioli
- install selene from its release binary - ([04ce993](https://github.com/sravioli/beacon.wz/commit/04ce993c1aa44d4f90bbc3b2c538189e8e62b1bc)) - sravioli

- - -

## [1.2.1](https://github.com/sravioli/beacon.wz/compare/ff2056ede536898ef82c77f804bd7ed13e0f08ee..1.2.1) - 2026-11-22
#### Bug Fixes
- (**api**) report failed checks instead of 'Already up to date' - ([c8bc988](https://github.com/sravioli/beacon.wz/commit/c8bc988c771ab8b766df8485c2cb04a7fa461637)) - sravioli
#### Documentation
- add minit.lua for reproducing bugs - ([cb11ed7](https://github.com/sravioli/beacon.wz/commit/cb11ed7a479f6c2d7f6c0922b72e4bfb670c8e4e)) - sravioli
#### Continuous Integration
- pass the release tag to the shell through env - ([c6fb5c6](https://github.com/sravioli/beacon.wz/commit/c6fb5c6ed6996070eab99bfbb8e054d1cf7919cd)) - sravioli
- release from the pushed tag - ([6ecaa6d](https://github.com/sravioli/beacon.wz/commit/6ecaa6dbf68882d7f393d9887c188fbdb2490165)) - sravioli
- count only the plugin's own files in coverage - ([7ad4cd3](https://github.com/sravioli/beacon.wz/commit/7ad4cd3ac35493c947f0fc74bcda55ceed488104)) - sravioli
- adapt workflows to cocogitto-action v4 - ([2b3ae54](https://github.com/sravioli/beacon.wz/commit/2b3ae544019d190bdc48e0fbf49a7370897a67ba)) - sravioli
- bump cocogitto/cocogitto-action - ([ff2056e](https://github.com/sravioli/beacon.wz/commit/ff2056ede536898ef82c77f804bd7ed13e0f08ee)) - dependabot[bot]
#### Refactoring
- (**channels**) trim command output with warp.string.trim - ([4b48e3b](https://github.com/sravioli/beacon.wz/commit/4b48e3b011be162b05c33fd832e7b0d45b3d749c)) - sravioli
- load log and ribbon from warp - ([c5dbf93](https://github.com/sravioli/beacon.wz/commit/c5dbf93d55feddd98d94cb3b2b0fced07cff8951)) - sravioli
- take the update badge glyph from sigil - ([4aa03dd](https://github.com/sravioli/beacon.wz/commit/4aa03ddc0cbdd87c7928a72aa26b19820d6d1546)) - sravioli

- - -

## [1.2.0](https://github.com/sravioli/beacon.wz/compare/8588b85ebd117432907779c42b047ad097c262ce..1.2.0) - 2026-11-16
#### Features
- (**mosaic**) show the number of updates and log which plugins can update - ([8588b85](https://github.com/sravioli/beacon.wz/commit/8588b85ebd117432907779c42b047ad097c262ce)) - sravioli
#### Bug Fixes
- (**api**) drop recorded updates after update_all without a reload - ([d054f21](https://github.com/sravioli/beacon.wz/commit/d054f211c077689afce85cd2a5cc18cb3037858b)) - sravioli
- (**api**) log recorded updates again after a config reload - ([69d4474](https://github.com/sravioli/beacon.wz/commit/69d4474a6433094ee5677fa2347bf582a780288b)) - sravioli

- - -

## [1.1.0](https://github.com/sravioli/beacon.wz/compare/e5881171f009a228055d14ec1f4a1bfc7e82c472..1.1.0) - 2026-11-16
#### Features
- (**mosaic**) add the beacon.update status bar module - ([e588117](https://github.com/sravioli/beacon.wz/commit/e5881171f009a228055d14ec1f4a1bfc7e82c472)) - sravioli

- - -

## [1.0.0](https://github.com/sravioli/beacon.wz/compare/f1c706d201e21918cacbf84427ec8baca819be35..1.0.0) - 2026-11-16
#### Features
- (**api**) watch multiple repositories - ([e0cf07b](https://github.com/sravioli/beacon.wz/commit/e0cf07b2376486abcec1d659272103417ebc72d9)) - sravioli
- (**api**) add non-blocking update scheduler - ([61ac230](https://github.com/sravioli/beacon.wz/commit/61ac230394748563e9dbf7b8e3735973570513ac)) - sravioli
- (**channels**) add stable and unstable checks - ([0487c39](https://github.com/sravioli/beacon.wz/commit/0487c399b0306e80e8258b00d45cc8dd6031418c)) - sravioli
- (**config**) validate options with warden - ([f641c5e](https://github.com/sravioli/beacon.wz/commit/f641c5ef64c5e9ee5360d5d17d3d0193fb622866)) - sravioli
- (**config**) add option validation - ([08a987b](https://github.com/sravioli/beacon.wz/commit/08a987b166a26e2285aea8e2160a3dccecb665df)) - sravioli
- (**deps**) add dependency loader and logger - ([437e814](https://github.com/sravioli/beacon.wz/commit/437e8144d44a03825a0dbe4d7b90c5fd5043e645)) - sravioli
#### Bug Fixes
- (**api**) drop recorded updates once installed - ([32f705c](https://github.com/sravioli/beacon.wz/commit/32f705cec837cae0b579a157fa9f3ab3e219ce42)) - sravioli
#### Performance Improvements
- (**bootstrap**) keep plugin list across reloads - ([6cb850e](https://github.com/sravioli/beacon.wz/commit/6cb850e57d0ca1d92e37482a2013f0e34575c081)) - sravioli
#### Documentation
- (**agents**) revert warden notes - ([057b5c0](https://github.com/sravioli/beacon.wz/commit/057b5c0cb850da74e3ae553f53b674e9a1e1e577)) - sravioli
- (**agents**) add repository guidelines - ([85a57fc](https://github.com/sravioli/beacon.wz/commit/85a57fce4f19dd82dd33ca6889e9b202b7f20b70)) - sravioli
- (**changelog**) prepare the changelog for cocogitto - ([acb8dc7](https://github.com/sravioli/beacon.wz/commit/acb8dc769f86055446da7bf96e18be4f9b906179)) - sravioli
- (**contributing**) document the signed-commit requirement - ([5ae41f9](https://github.com/sravioli/beacon.wz/commit/5ae41f9bb2ea483003225170d83b6595b9318439)) - sravioli
- (**contributing**) unify guides and templates - ([13210e7](https://github.com/sravioli/beacon.wz/commit/13210e7b330ad91111a1f25a24fc60fa35febd1e)) - sravioli
- (**readme**) unify badge style and add release badge - ([3fa9530](https://github.com/sravioli/beacon.wz/commit/3fa953062a06a769e73d3f2929d2e860f839fbf5)) - sravioli
- (**readme**) drop AGENTS.md link - ([bed4e2a](https://github.com/sravioli/beacon.wz/commit/bed4e2ad4509fa78d85fa3924a4c735d293db740)) - sravioli
- (**readme**) document option validation - ([808769f](https://github.com/sravioli/beacon.wz/commit/808769fef0b3fcc565a14c1bb92b655a7263939c)) - sravioli
- (**readme**) update plugin READMEs - ([2727ecb](https://github.com/sravioli/beacon.wz/commit/2727ecbaa7a852de3a9abee87ffcbddb2c4e4ad4)) - sravioli
- (**readme**) document beacon usage - ([cf04569](https://github.com/sravioli/beacon.wz/commit/cf045698f0f7ea422032ae220a6b9e3ee549d34e)) - sravioli
- document working-tree local checkout setup - ([e3dc7e2](https://github.com/sravioli/beacon.wz/commit/e3dc7e2defb07abf5e0365e4dd3185aea5e221ba)) - sravioli
- add contributing guide and templates - ([d7bcad0](https://github.com/sravioli/beacon.wz/commit/d7bcad0801a90c92f25d7ac7e947b786951f6251)) - sravioli
#### Tests
- (**config**) cover option validation - ([1949312](https://github.com/sravioli/beacon.wz/commit/1949312421293610828ef689097ee819356030ee)) - sravioli
#### Build system
- add lint tooling and test harness - ([793e12b](https://github.com/sravioli/beacon.wz/commit/793e12bd21aca7c6c026c5ea7e05037d4eb85254)) - sravioli
#### Continuous Integration
- (**tests**) clone warden.wz for specs - ([a556d8d](https://github.com/sravioli/beacon.wz/commit/a556d8d8e1649fbc051d34d0c2ab9df6756749bb)) - sravioli
- build the API reference from a majority of three LuaLS runs - ([46fac36](https://github.com/sravioli/beacon.wz/commit/46fac366d334403882132d2591c473ece3991ac9)) - sravioli
- pin StyLua to 2.6.0 and update the actions - ([82c8525](https://github.com/sravioli/beacon.wz/commit/82c8525ed50aa599c91542bf10c5ccc3cadd6000)) - sravioli
- fix the flaky API check and the EditorConfig rate limit - ([0a68b5b](https://github.com/sravioli/beacon.wz/commit/0a68b5ba0ac7e19ba9a0f5ca5ce646444bc8468e)) - sravioli
- add lint, release and test workflows - ([3bbc72f](https://github.com/sravioli/beacon.wz/commit/3bbc72f4d6ade4ca3722f7e8c554749e9f7a685e)) - sravioli

- - -

