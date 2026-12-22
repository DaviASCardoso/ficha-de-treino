#!/usr/bin/env python3
"""Tradutor mínimo de .class (bytecode JVM gerado pelo javac) para smali.

Existe porque não há d8/dx disponível aqui. Cobre só o subconjunto de instruções
que o código nativo deste app usa e falha com erro claro em qualquer outra coisa.
Cada palavra da pilha JVM vira um registrador fixo, então a tradução é mecânica:
  local i (parâmetro)      -> p{i}
  local i (não parâmetro)  -> v{i-P}
  pilha, profundidade d    -> v{(L-P)+d}
Exige locals+stack <= 16 por método, pra todo registrador caber em 4 bits.
"""
import struct, sys


def mutf8(b):
    return b.decode('utf-8', 'surrogatepass')


class Cls:
    def __init__(self, data):
        self.d = data
        self.o = 8
        n = self.u2()
        self.cp = [None] * n
        i = 1
        while i < n:
            t = self.u1()
            if t == 1:
                ln = self.u2(); self.cp[i] = ('utf', mutf8(self.d[self.o:self.o + ln])); self.o += ln
            elif t == 3: self.cp[i] = ('int', struct.unpack('>i', self.rd(4))[0])
            elif t == 4: self.cp[i] = ('float', struct.unpack('>f', self.rd(4))[0])
            elif t == 5: self.cp[i] = ('long', struct.unpack('>q', self.rd(8))[0]); i += 1
            elif t == 6: self.cp[i] = ('double', struct.unpack('>d', self.rd(8))[0]); i += 1
            elif t == 7: self.cp[i] = ('class', self.u2())
            elif t == 8: self.cp[i] = ('string', self.u2())
            elif t in (9, 10, 11): self.cp[i] = ({9: 'field', 10: 'method', 11: 'imethod'}[t], self.u2(), self.u2())
            elif t == 12: self.cp[i] = ('nat', self.u2(), self.u2())
            else: raise SystemExit('constante não suportada: %d' % t)
            i += 1
        self.access = self.u2(); self.this = self.cname(self.u2()); self.super = self.cname(self.u2())
        self.ifaces = [self.cname(self.u2()) for _ in range(self.u2())]
        self.fields = [self.member() for _ in range(self.u2())]
        self.methods = [self.member() for _ in range(self.u2())]

    def rd(self, n):
        b = self.d[self.o:self.o + n]; self.o += n; return b

    def u1(self): return self.rd(1)[0]
    def u2(self): return struct.unpack('>H', self.rd(2))[0]
    def u4(self): return struct.unpack('>I', self.rd(4))[0]
    def utf(self, i): return self.cp[i][1]
    def cname(self, i): return self.utf(self.cp[i][1])

    def ref(self, i):
        k, c, nt = self.cp[i]
        return self.cname(c), self.utf(self.cp[nt][1]), self.utf(self.cp[nt][2])

    def member(self):
        m = {'access': self.u2(), 'name': self.utf(self.u2()), 'desc': self.utf(self.u2()), 'attrs': {}}
        for _ in range(self.u2()):
            n = self.utf(self.u2()); ln = self.u4(); m['attrs'][n] = self.rd(ln)
        return m


def tdesc(internal):
    return internal if internal.startswith('[') else 'L%s;' % internal


def parse_desc(desc):
    args = []; i = 1
    while desc[i] != ')':
        j = i
        while desc[j] == '[': j += 1
        if desc[j] == 'L': j = desc.index(';', j)
        args.append(desc[i:j + 1]); i = j + 1
    return args, desc[i + 1:]


def words(t):
    return 2 if t in ('J', 'D') else 1


def kind(t):
    return 'J' if t in ('J', 'D') else ('L' if t[0] in 'L[' else 'I')


def esc(s):
    out = ''
    for ch in s:
        if ch == '\\': out += '\\\\'
        elif ch == '"': out += '\\"'
        elif ch == '\n': out += '\\n'
        elif ch == '\t': out += '\\t'
        elif ord(ch) < 32 or ord(ch) > 126: out += '\\u%04x' % ord(ch)
        else: out += ch
    return out


FLAGS_M = [(1, 'public'), (2, 'private'), (4, 'protected'), (8, 'static'), (0x10, 'final'), (0x20, 'synchronized'),
           (0x40, 'bridge'), (0x80, 'varargs'), (0x400, 'abstract'), (0x1000, 'synthetic')]
FLAGS_F = [(1, 'public'), (2, 'private'), (4, 'protected'), (8, 'static'), (0x10, 'final'), (0x40, 'volatile'),
           (0x80, 'transient'), (0x1000, 'synthetic')]
FLAGS_C = [(1, 'public'), (0x10, 'final'), (0x200, 'interface'), (0x400, 'abstract'), (0x1000, 'synthetic')]


def flags(v, table):
    return ' '.join(n for b, n in table if v & b)


def method(c, m):
    out = []
    acc = m['access']
    f = flags(acc, FLAGS_M)
    if m['name'] in ('<init>', '<clinit>'): f = (f + ' constructor').strip()
    out.append('.method %s %s%s' % (f, m['name'], m['desc']))
    code = m['attrs']['Code']
    max_stack, max_locals, clen = struct.unpack('>HHI', code[:8])
    bc = code[8:8 + clen]
    o = 8 + clen
    ne = struct.unpack('>H', code[o:o + 2])[0]; o += 2
    exc = []
    for _ in range(ne):
        s, e, h, t = struct.unpack('>HHHH', code[o:o + 8]); o += 8
        exc.append((s, e, h, c.cname(t) if t else None))
    args, ret = parse_desc(m['desc'])
    P = (0 if acc & 8 else 1) + sum(words(a) for a in args)
    L, S = max_locals, max_stack
    if L + S > 16:
        raise SystemExit('%s.%s: locals+stack=%d > 16; divida o método' % (c.this, m['name'], L + S))
    out.append('    .registers %d' % (L + S))
    if 'RuntimeVisibleAnnotations' in m['attrs']:
        a = m['attrs']['RuntimeVisibleAnnotations']
        n = struct.unpack('>H', a[:2])[0]; p = 2
        for _ in range(n):
            ti, np_ = struct.unpack('>HH', a[p:p + 4]); p += 4
            if np_: raise SystemExit('anotação com parâmetros não suportada')
            out.append('    .annotation runtime %s\n    .end annotation' % c.utf(ti))

    def loc(i): return 'p%d' % i if i < P else 'v%d' % (i - P)
    def st(d): return 'v%d' % (L - P + d)

    labels = set()
    for s, e, h, t in exc: labels.update((s, e, h))
    handlers = {h for _, _, h, _ in exc}
    # primeira passada: alvos de desvio
    pc = 0
    BR = {153: 'eqz', 154: 'nez', 155: 'ltz', 156: 'gez', 157: 'gtz', 158: 'lez', 198: 'eqz', 199: 'nez'}
    BR2 = {159: 'eq', 160: 'ne', 161: 'lt', 162: 'ge', 163: 'gt', 164: 'le', 165: 'eq', 166: 'ne'}
    LEN = {}
    for op in list(range(0, 16)) + list(range(26, 54)) + list(range(59, 132)) + list(range(133, 153)) + list(range(172, 178)) + [87, 88, 89, 190, 191]:
        LEN[op] = 1
    for op in (16, 18, 21, 22, 23, 24, 25, 54, 55, 56, 57, 58, 188): LEN[op] = 2
    for op in (17, 19, 20, 132, 167, 178, 179, 180, 181, 182, 183, 184, 187, 189, 192, 193) + tuple(BR) + tuple(BR2): LEN[op] = 3
    LEN[185] = 5
    while pc < clen:
        op = bc[pc]
        if op not in LEN: raise SystemExit('%s.%s: opcode %d não suportado' % (c.this, m['name'], op))
        if op in BR or op in BR2 or op == 167:
            labels.add(pc + struct.unpack('>h', bc[pc + 1:pc + 3])[0])
        pc += LEN[op]

    stack = []          # um item por palavra: 'I', 'L', 'J', 'J2'
    saved = {}
    dead = False
    pc = 0

    def push(k):
        if k == 'J': stack.extend(['J', 'J2'])
        else: stack.append(k)
        if len(stack) > S: raise SystemExit('pilha estourou em %s.%s pc %d' % (c.this, m['name'], pc))

    def pop(k=None):
        t = stack.pop()
        if t == 'J2': t = stack.pop()
        if k and t != k: raise SystemExit('%s.%s pc %d: esperava %s na pilha, veio %s' % (c.this, m['name'], pc, k, t))
        return t

    def top(): return len(stack)
    MV = {'I': 'move', 'L': 'move-object', 'J': 'move-wide'}
    emit = out.append
    while pc < clen:
        op = bc[pc]
        if pc in labels:
            if pc in handlers:
                stack = ['L']
            elif dead:
                if pc not in saved: raise SystemExit('%s.%s pc %d: estado da pilha desconhecido' % (c.this, m['name'], pc))
                stack = list(saved[pc])
            elif pc in saved and saved[pc] != stack:
                raise SystemExit('%s.%s pc %d: pilhas diferentes no encontro' % (c.this, m['name'], pc))
            emit('    :L%d' % pc)
            if pc in handlers: emit('    move-exception %s' % st(0))
        elif dead:
            raise SystemExit('%s.%s pc %d: código inalcançável sem rótulo' % (c.this, m['name'], pc))
        dead = False
        a1 = bc[pc + 1] if pc + 1 < clen else 0
        a2 = struct.unpack('>H', bc[pc + 1:pc + 3])[0] if pc + 2 < clen else 0
        rel = struct.unpack('>h', bc[pc + 1:pc + 3])[0] if pc + 2 < clen else 0

        def load(k, n):
            emit('    %s %s, %s' % (MV[k], st(top()), loc(n))); push(k)

        def store(k, n):
            pop(k); emit('    %s %s, %s' % (MV[k], loc(n), st(top())))

        def const_i(v):
            emit('    const %s, %s' % (st(top()), hex(v) if v >= 0 else '-' + hex(-v))); push('I')

        def const_j(v):
            emit('    const-wide %s, %sL' % (st(top()), hex(v) if v >= 0 else '-' + hex(-v))); push('J')

        def ldc(i):
            k = c.cp[i]
            if k[0] == 'int': const_i(k[1])
            elif k[0] == 'string':
                emit('    const-string %s, "%s"' % (st(top()), esc(c.utf(k[1])))); push('L')
            elif k[0] == 'class':
                emit('    const-class %s, %s' % (st(top()), tdesc(c.utf(k[1])))); push('L')
            elif k[0] == 'long': const_j(k[1])
            else: raise SystemExit('ldc %s não suportado' % k[0])

        if op == 1: emit('    const %s, 0x0' % st(top())); push('L')
        elif 2 <= op <= 8: const_i(op - 3)
        elif op in (9, 10): const_j(op - 9)
        elif op == 16: const_i(struct.unpack('b', bytes([a1]))[0])
        elif op == 17: const_i(struct.unpack('>h', bc[pc + 1:pc + 3])[0])
        elif op == 18: ldc(a1)
        elif op in (19, 20): ldc(a2)
        elif op == 21: load('I', a1)
        elif op == 22: load('J', a1)
        elif op == 25: load('L', a1)
        elif 26 <= op <= 29: load('I', op - 26)
        elif 30 <= op <= 33: load('J', op - 30)
        elif 42 <= op <= 45: load('L', op - 42)
        elif op == 54: store('I', a1)
        elif op == 55: store('J', a1)
        elif op == 58: store('L', a1)
        elif 59 <= op <= 62: store('I', op - 59)
        elif 63 <= op <= 66: store('J', op - 63)
        elif 75 <= op <= 78: store('L', op - 75)
        elif op in (79, 80, 83):          # iastore, lastore, aastore
            k = {79: 'I', 80: 'J', 83: 'L'}[op]
            pop(k); v = st(top()); pop('I'); i = st(top()); pop('L'); a = st(top())
            emit('    %s %s, %s, %s' % ({79: 'aput', 80: 'aput-wide', 83: 'aput-object'}[op], v, a, i))
        elif op == 87: pop()
        elif op == 89:
            k = stack[-1]
            if k not in ('I', 'L'): raise SystemExit('dup de valor largo')
            emit('    %s %s, %s' % (MV[k], st(top()), st(top() - 1))); push(k)
        elif op in (97, 101, 105):        # ladd, lsub, lmul
            pop('J'); b = st(top()); pop('J'); a = st(top())
            emit('    %s-long/2addr %s, %s' % ({97: 'add', 101: 'sub', 105: 'mul'}[op], a, b)); push('J')
        elif op == 133:                   # i2l
            pop('I'); r = st(top()); emit('    int-to-long %s, %s' % (r, r)); push('J')
        elif op == 148:                   # lcmp
            pop('J'); b = st(top()); pop('J'); a = st(top())
            emit('    cmp-long %s, %s, %s' % (a, a, b)); push('I')
        elif op in BR:
            pop('L' if op >= 198 else 'I'); t = pc + rel
            emit('    if-%s %s, :L%d' % (BR[op], st(top()), t))
            if saved.setdefault(t, list(stack)) != stack: raise SystemExit('pilha inconsistente no desvio pc %d' % pc)
        elif op in BR2:
            k = 'L' if op >= 165 else 'I'
            pop(k); b = st(top()); pop(k); a = st(top()); t = pc + rel
            emit('    if-%s %s, %s, :L%d' % (BR2[op], a, b, t))
            if saved.setdefault(t, list(stack)) != stack: raise SystemExit('pilha inconsistente no desvio pc %d' % pc)
        elif op == 167:
            t = pc + rel; emit('    goto :L%d' % t)
            if saved.setdefault(t, list(stack)) != stack: raise SystemExit('pilha inconsistente no goto pc %d' % pc)
            dead = True
        elif op == 172: pop('I'); emit('    return %s' % st(top())); dead = True
        elif op == 173: pop('J'); emit('    return-wide %s' % st(top())); dead = True
        elif op == 176: pop('L'); emit('    return-object %s' % st(top())); dead = True
        elif op == 177: emit('    return-void'); dead = True
        elif op in (178, 180, 179, 181):
            cls_, name, desc = c.ref(a2); k = kind(desc)
            suf = {'Z': '-boolean', 'B': '-byte', 'C': '-char', 'S': '-short', 'I': '', 'J': '-wide'}.get(desc, '-object')
            fr = '%s->%s:%s' % (tdesc(cls_), name, desc)
            if op == 178: emit('    sget%s %s, %s' % (suf, st(top()), fr)); push(k)
            elif op == 180:
                pop('L'); r = st(top()); emit('    iget%s %s, %s, %s' % (suf, r, r, fr)); push(k)
            elif op == 179: pop(k); emit('    sput%s %s, %s' % (suf, st(top()), fr))
            else:
                pop(k); v = st(top()); pop('L'); emit('    iput%s %s, %s, %s' % (suf, v, st(top()), fr))
        elif op in (182, 183, 184, 185):
            cls_, name, desc = c.ref(a2)
            margs, mret = parse_desc(desc)
            n = sum(words(a) for a in margs) + (0 if op == 184 else 1)
            for a in reversed(margs): pop(kind(a))
            if op != 184: pop('L')
            base = top()
            if op == 182: iv = 'invoke-virtual'
            elif op == 184: iv = 'invoke-static'
            elif op == 185: iv = 'invoke-interface'
            elif name == '<init>' or cls_ == c.this: iv = 'invoke-direct'
            else: iv = 'invoke-super'
            target = '%s->%s%s' % (tdesc(cls_), name, desc)
            if n > 5: emit('    %s/range {%s .. %s}, %s' % (iv, st(base), st(base + n - 1), target))
            else: emit('    %s {%s}, %s' % (iv, ', '.join(st(base + i) for i in range(n)), target))
            if mret != 'V':
                k = kind(mret)
                emit('    %s %s' % ({'I': 'move-result', 'L': 'move-result-object', 'J': 'move-result-wide'}[k], st(top()))); push(k)
        elif op == 187:
            emit('    new-instance %s, %s' % (st(top()), tdesc(c.cname(a2)))); push('L')
        elif op == 188:
            pop('I'); r = st(top())
            t = {4: '[Z', 5: '[C', 8: '[B', 9: '[S', 10: '[I', 11: '[J'}[a1]
            emit('    new-array %s, %s, %s' % (r, r, t)); push('L')
        elif op == 189:
            pop('I'); r = st(top()); emit('    new-array %s, %s, [%s' % (r, r, tdesc(c.cname(a2)))); push('L')
        elif op == 192:
            pop('L'); emit('    check-cast %s, %s' % (st(top()), tdesc(c.cname(a2)))); push('L')
        elif op == 193:
            pop('L'); r = st(top()); emit('    instance-of %s, %s, %s' % (r, r, tdesc(c.cname(a2)))); push('I')
        else:
            raise SystemExit('%s.%s: opcode %d não suportado' % (c.this, m['name'], op))
        pc += LEN[op]
    if clen in labels: emit('    :L%d' % clen)
    for s, e, h, t in exc:
        if t: emit('    .catch L%s; {:L%d .. :L%d} :L%d' % (t, s, e, h))
        else: emit('    .catchall {:L%d .. :L%d} :L%d' % (s, e, h))
    out.append('.end method')
    return '\n'.join(out)


def convert(path):
    c = Cls(open(path, 'rb').read())
    out = ['.class %s L%s;' % (flags(c.access, FLAGS_C), c.this), '.super L%s;' % c.super]
    for i in c.ifaces: out.append('.implements L%s;' % i)
    out.append('')
    for f in c.fields:
        line = '.field %s %s:%s' % (flags(f['access'], FLAGS_F), f['name'], f['desc'])
        if 'ConstantValue' in f['attrs']:
            k = c.cp[struct.unpack('>H', f['attrs']['ConstantValue'])[0]]
            if k[0] == 'string': line += ' = "%s"' % esc(c.utf(k[1]))
            elif k[0] == 'int': line += ' = %s' % hex(k[1])
            elif k[0] == 'long': line += ' = %sL' % hex(k[1])
        out.append(line)
    out.append('')
    for m in c.methods:
        out.append(method(c, m)); out.append('')
    return c.this, '\n'.join(out)


if __name__ == '__main__':
    import os
    dst = sys.argv[1]
    for p in sys.argv[2:]:
        name, text = convert(p)
        f = os.path.join(dst, name + '.smali')
        os.makedirs(os.path.dirname(f), exist_ok=True)
        open(f, 'w', encoding='utf-8').write(text)
        print('ok', name)
