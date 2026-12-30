-- oink.industries
-- lua source: lua/zarev/vp/za0605/ew0605_bullet__emit_glow.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r5 = A.EmtMat2Attr[1]
			r6 = A.EmtMat2Attr[2]
			r7 = A.EmtMat2Attr[3]
			r8 = A.EmtMat1Attr[1]
			r9 = A.EmtMat1Attr[2]
			r10 = A.EmtMat1Attr[3]
			r11 = A.EmtMat0Attr[1]
			r12 = A.EmtMat0Attr[2]
			r13 = A.EmtMat0Attr[3]
			r14 = A.RandomAttr[1]
			r15 = A.RandomAttr[2]
			r16 = A.RandomAttr[3]
			r17 = (r2 * r5)
			r5 = (r2 * r8)
			r8 = fma(r3, r6, r17)
			r17 = (r2 * r11)
			r2 = fma(r3, r9, r5)
			r5 = fma(r3, r12, r17)
			r12 = (r15 * 2.0)
			r17 = (r14 + r15)
			r3 = floor(r12)
			r12 = (r15 + r16)
			r9 = (r14 + r16)
			r11 = (r16 * 2.0)
			r6 = (r14 * 2.0)
			r18 = floor(r11)
			r11 = fma(r17, 0.5, (-0.5))
			r17 = floor(r6)
			r6 = fma(r12, 0.5, (-0.5))
			r12 = fma(r9, 0.5, (-0.5))
			r9 = fma(r4, r7, r8)
			r7 = (r3 < 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = fma(r4, r13, r5)
			r5 = (r3 > 0.0)
			r3 = (r5 and 1.0 or 0.0)
			r5 = fma(r4, r10, r2)
			r2 = (r18 < 0.0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r8)
			r8 = (r2 + r3)
			r3 = A.InitRotateAttr[1]
			r2 = A.InitRotateAttr[2]
			r4 = A.InitRotateAttr[3]
			r13 = (r18 > 0.0)
			r18 = (r13 and 1.0 or 0.0)
			r13 = (r11 * 0)
			r11 = (r17 < 0.0)
			r19 = (r11 and 1.0 or 0.0)
			r11 = (r6 * 0)
			r6 = (r17 > 0.0)
			r17 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r10)
			r10 = (r6 + r18)
			K[17] = (r7 + D[4][4])
			r7 = fma(r13, 2.0, 0)
			r13 = (0.0 - r19)
			r19 = (r13 + r17)
			r17 = fma(r11, 2.0, 0)
			r11 = (r8 * 0)
			r8 = (r12 * 0)
			r12 = (r10 * 0)
			K[30] = (r5 + D[5][4])
			r5 = (r19 * 0)
			r19 = (0.0 - K[17])
			r10 = (r19 + W[17][1])
			r19 = (r7 * r11)
			r13 = fma(r8, 2.0, 0)
			K[11] = (r9 + D[6][4])
			r9 = (r11 * r3)
			r11 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r6 = A.ScaleAttr[3]
			r18 = (r5 * r4)
			r20 = (0.0 - K[30])
			r21 = (r20 + W[17][2])
			r20 = (r10 * r10)
			r22 = (r12 * r2)
			r23 = fma(r19, (-2.0), r7)
			r7 = fma(r9, (-2.0), r3)
			r3 = fma(r18, (-2.0), r4)
			r18 = (0.0 - K[11])
			r4 = (r18 + W[17][3])
			r18 = fma(r21, r21, r20)
			r20 = fma(r22, (-2.0), r2)
			r22 = (r13 * r5)
			r5 = (r17 * r12)
			r12 = (r16 + (-0.5))
			r16 = mn(0.0, r14)
			r2 = fma(r4, r4, r18)
			r18 = (r14 + (-0.5))
			r14 = rsq(r2)
			r9 = (r15 + (-0.5))
			r15 = sqrt(r2)
			r2 = (r16 + (-0.0))
			r16 = clamp(r2, 0.0, 1.0)
			r2 = fma(r22, (-2.0), r13)
			r22 = fma(r12, 0, r3)
			r12 = fma(r5, (-2.0), r17)
			r5 = fma(r18, 0, r7)
			r18 = fma(r9, 6.2831840515136719, r20)
			r20 = (r16 + r11)
			r11 = (r8 * 1)
			r8 = fma(r2, r1, r22)
			r22 = (r6 * 1)
			K[18] = (r4 * r14)
			K[13] = (r10 * r14)
			K[21] = (r21 * r14)
			r21 = fma(r23, r1, r5)
			r5 = fma(r12, r1, r18)
			r12 = (r20 * 1)
			r20 = (0.0 - W[1][2])
			r18 = (K[18] * r20)
			K[8] = (r11 * D[3][3])
			r11 = (0.0 - W[1][3])
			r20 = (K[13] * r11)
			K[24] = (r22 * D[3][4])
			r22 = cos(r8)
			r11 = (0.0 - W[1][3])
			r1 = (0.0 - r18)
			r18 = fma(K[21], r11, r1)
			K[16] = (r12 * D[3][2])
			r12 = sin(r21)
			r1 = cos(r21)
			r21 = sin(r8)
			r8 = (0.0 - W[1][1])
			r11 = (K[21] * r8)
			r8 = cos(r5)
			r23 = (0.0 - W[1][1])
			r14 = (0.0 - r20)
			r20 = fma(K[18], r23, r14)
			r14 = sin(r5)
			r5 = (r18 * r18)
			r23 = (0.0 - W[1][2])
			r10 = (0.0 - r11)
			r11 = fma(K[13], r23, r10)
			r23 = fma(r20, r20, r5)
			K[12] = (r22 * r12)
			K[7] = (0.0 - r21)
			r5 = (r12 * r8)
			r10 = (r12 * r14)
			K[15] = (r22 * r1)
			r12 = (r1 * r14)
			r4 = fma(r11, r11, r23)
			r23 = (r1 * r8)
			K[28] = (r22 * r8)
			r8 = rsq(r4)
			K[19] = (r22 * r14)
			r22 = (0.0 - r12)
			K[9] = fma(r21, r5, r22)
			K[10] = fma(r21, r23, r10)
			K[31] = fma(r21, r10, r23)
			r10 = (0.0 - r5)
			K[29] = fma(r21, r12, r10)
			r21 = mn(r15, 5)
			K[27] = (r20 * r8)
			K[25] = (r11 * r8)
			K[14] = (r18 * r8)
			r18 = (K[18] * K[27])
			r8 = (K[13] * K[25])
			r11 = (K[21] * K[14])
			r20 = (0.0 - r18)
			K[22] = fma(K[21], K[25], r20)
			r20 = (0.0 - r8)
			K[26] = fma(K[18], K[14], r20)
			r20 = (0.0 - r11)
			K[23] = fma(K[13], K[27], r20)
			K[20] = (r21 * 0.20000000000000001)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r5)
			r5 = (K[16] * r8)
			r8 = (K[24] * r7)
			r7 = (r6 * K[7])
			r9 = (r6 * K[15])
			r10 = (r6 * K[12])
			r6 = fma(r5, K[28], r7)
			r7 = fma(r5, K[10], r9)
			r9 = fma(K[19], r8, r6)
			r6 = fma(r5, K[9], r10)
			r10 = fma(K[29], r8, r7)
			r7 = (K[14] * r9)
			r5 = (K[27] * r9)
			r11 = fma(K[31], r8, r6)
			r8 = (K[25] * r9)
			r9 = fma(K[22], r10, r7)
			r7 = fma(K[26], r10, r5)
			r5 = fma(K[23], r10, r8)
			r8 = fma(K[13], r11, r9)
			r9 = fma(K[21], r11, r7)
			r7 = fma(K[18], r11, r5)
			r11 = (0.0 + r8)
			r8 = (0.0 + r9)
			r9 = fma(r11, K[20], K[17])
			r11 = (0.0 + r7)
			r7 = fma(r8, K[20], K[30])
			r8 = (r9 * W[0][1])
			r5 = (r9 * W[1][1])
			r10 = fma(r11, K[20], K[11])
			r11 = (r9 * W[2][1])
			r6 = fma(r7, W[0][2], r8)
			r8 = fma(r7, W[1][2], r5)
			r5 = fma(r7, W[2][2], r11)
			r11 = fma(r10, W[0][3], r6)
			r6 = (r9 * W[3][1])
			r12 = fma(r10, W[1][3], r8)
			r8 = fma(r10, W[2][3], r5)
			r5 = (r11 + W[0][4])
			r11 = fma(r7, W[3][2], r6)
			r6 = (r12 + W[1][4])
			r12 = (r8 + W[2][4])
			r8 = (r5 * W[7][1])
			r13 = (r5 * W[6][1])
			r5 = fma(r10, W[3][3], r11)
			r11 = (r9 * W[9][1])
			r14 = (r12 + 0)
			r12 = fma(r6, W[7][2], r8)
			r8 = (r5 + W[3][4])
			r5 = fma(r6, W[6][2], r13)
			r13 = fma(r14, W[7][3], r12)
			r12 = (r9 * W[8][1])
			r6 = (r9 * W[11][1])
			r9 = fma(r7, W[9][2], r11)
			r11 = fma(r8, W[7][4], r13)
			r13 = (1.0 / r11)
			r11 = fma(r7, W[8][2], r12)
			r12 = fma(r14, W[6][3], r5)
			r14 = fma(r10, W[9][3], r9)
			r9 = fma(r7, W[11][2], r6)
			r7 = fma(r10, W[8][3], r11)
			r11 = fma(r8, W[6][4], r12)
			r12 = (r14 + W[9][4])
			r14 = fma(r10, W[11][3], r9)
			r10 = (r7 + W[8][4])
			r7 = (r11 * r13)
			r11 = (r14 + W[11][4])
			r14 = (r11 * r7)
			r2 = r10
			r4 = r12
			r1 = r14
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

