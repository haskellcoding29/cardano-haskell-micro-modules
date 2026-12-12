# 💎 Cardano Pure Haskell Micro-Modules Suite (4대 코어 모듈)

> **아키텍트 & 개발자**: Paul Ko (Cardano Official Ambassador & DRep)  
> **공식 연구 포털**: [Aura Core Research (ipclub29.com)](https://ipclub29.com/) · [전체 아카이브](https://ipclub29.com/archive)  
> **프로젝트**: 초경량 제로 의존성 순수 하스켈 카르다노 모듈러 라이브러리 스위트  
> **라이선스**: Apache-2.0  

---

## 📌 프로젝트 개요 (Overview)
기존 카르다노 노드(`cardano-node`)나 렛저(`cardano-ledger`)의 무거운 수십 기가바이트 의존성(Cabal Hell / Nix)을 완전히 배제하고, **순수 하스켈 표준 라이브러리(Prelude)만으로 카르다노의 4대 핵심 로직을 0.001초 만에 실행하는 초경량 독립 모듈 스위트**입니다.

---

## 📦 완성된 카르다노 4대 코어 모듈 (The 4 Core Micro-Modules)

### 1️⃣ [`CardanoAddressValidator.hs`](CardanoAddressValidator.hs) (CIP-19 주소 검증기)
- **CIP-19 Bech32 주소 검증**: `addr1`(메인넷 결제), `stake1`(스테이킹 계정), `drep1`(CIP-1694 거버넌스 DRep), `addr_test1`(테스트넷)
- **BCH 다항식 32비트 체크섬 검증**: 위조 주소 100% 감지 및 차단
- **설계 논문**: [Aura Core #3 — 순수 하스켈 CIP-19 주소 검증기 명세](https://ipclub29.com/posts/aura-core-3-address-validator)

### 2️⃣ [`CardanoCoin.hs`](CardanoCoin.hs) (에이다 ₳ 원장 수량 연산기)
- **언더플로우/오버플로우 방어 (Safe Arithmetic)**: 음수 수량 발생 시 즉시 방어
- **JOY/HOPE 풀 5일 주기 에포크 보상 계산기**: 유리수(Rational) 기반 무결점 보상 분배
- **1 러블레이스 더스트(Dust) 무손실 분할 알고리즘**: N명 분배 시 0.000001 ₳ 오차도 없이 총합 100% 보존
- **eUTxO Min-ADA 계산기**: 스마트 계약 데이텀(Datum) 바이트 크기별 최소 잠금 에이다 자동 계산
- **설계 논문**: [Aura Core #2 — 순수 하스켈 Coin 원장 수량 시스템](https://ipclub29.com/posts/aura-core-2-pure-haskell-coin)

### 3️⃣ [`CardanoBlake2b.hs`](CardanoBlake2b.hs) (블록체인 지문 암호학 해시 엔진)
- **RFC 7693 표준 100% 준수**: 카르다노 메인넷 트랜잭션 ID (Blake2b-256 / 32바이트)
- **PubKeyHash / 거버넌스 ID 엔진**: 지갑 공개키 해시 (Blake2b-224 / 28바이트)
- **C 라이브러리(libsodium) 제로 의존성**: 순수 하스켈 비트 연산으로 1초 빌드 및 초고속 실행
- **설계 논문**: [Aura Core #1 — C FFI를 배제한 순수 하스켈 Blake2b 구현](https://ipclub29.com/posts/aura-core-1-pure-haskell-blake2b)

### 4️⃣ [`CardanoMerkleTree.hs`](CardanoMerkleTree.hs) (하이드라 L2 & ZK 머클트리 엔진)
- **$O(\log N)$ 크립토그래픽 멤버십 증명 (Merkle Inclusion Proof)**: Layer-2 Hydra Head 스냅샷 및 Midnight ZK 롤업 검증
- **위조 데이터 방어 (Fraud Proof)**: 변조된 트랜잭션 및 위조 잔고 수학적 100% 차단
- **설계 논문**: [Aura Core #4 — 순수 하스켈 Merkle Tree 증명 엔진](https://ipclub29.com/posts/aura-core-4-pure-haskell-merkle-tree)

---

## ⚡ 전체 4대 테스트 스위트 일괄 실행 방법 (How to Run All Tests)

```bash
# 1. 주소 검증기 테스트 실행
ghc -O2 TestValidator.hs -o TestValidator.exe; ./TestValidator.exe

# 2. 코인 원장 연산기 테스트 실행
ghc -O2 TestCoin.hs -o TestCoin.exe; ./TestCoin.exe

# 3. 블레이크2b 암호학 해시 엔진 테스트 실행
ghc -O2 TestBlake2b.hs -o TestBlake2b.exe; ./TestBlake2b.exe

# 4. 하이드라 머클트리 암호학 증명 테스트 실행
ghc -O2 TestMerkleTree.hs -o TestMerkleTree.exe; ./TestMerkleTree.exe
```

---

## 📚 Aura Core Research 공식 기술 문서

본 4대 모듈의 수학적 명세와 확장 아키텍처 연구 시리즈는 **[Aura Core Research (ipclub29.com)](https://ipclub29.com/)** 에서 전체 공개하고 있습니다.

- [Aura 5세대 블록체인 종합 백서 (AI 자율 에이전트 × 순수 함수형 분산원장)](https://ipclub29.com/posts/aura-core-5-5th-gen-blockchain-whitepaper)
- [Aiken 스마트 컨트랙트 종합 정리 및 실전 생명주기 가이드](https://ipclub29.com/posts/aura-core-56-aiken-smart-contract-comprehensive-guide)
- [카르다노의 다음 경쟁: Leios, Hydra, Midnight, RealFi](https://ipclub29.com/posts/aura-core-62-cardano-next-competition-leios-hydra-midnight-realfi)
- [전체 62편 기술 연구 아카이브 바로가기](https://ipclub29.com/archive)
