-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_end__aura_copy2.lua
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
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r1 + D[2][4])
			r8 = (r4 + r5)
			r9 = (r5 + r2)
			r10 = (r4 + r2)
			r11 = fma(r8, 0.5, (-0.5))
			r8 = (r4 * 2.0)
			r12 = fma(r9, 0.5, (-0.5))
			r9 = floor(r8)
			r8 = fma(r10, 0.5, (-0.5))
			r10 = (r9 < 0.0)
			r13 = (r10 and 1.0 or 0.0)
			r10 = (r9 > 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = (r5 * 2.0)
			r14 = (r2 * 2.0)
			r15 = floor(r10)
			r10 = floor(r14)
			r14 = (r3 + 0)
			r16 = (0.0 - r13)
			r13 = (r16 + r9)
			r16 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r18 = fma(r14, 4.550000063329934, 0)
			r19 = fma(r14, 4.550000063329934, 0)
			r20 = fma(r14, 4.550000063329934, 0)
			r14 = A.ScaleAttr[4]
			r21 = (r3 + (-0.20000000298023224))
			r22 = (r15 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r3 + (-0.52999997138977051))
			r24 = (r10 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r7 * r7)
			r26 = (r15 > 0.0)
			r15 = (r26 and 1.0 or 0.0)
			r26 = fma(1.5151514795748182, r21, 0.9100000262260437)
			r27 = (r10 > 0.0)
			r10 = (r27 and 1.0 or 0.0)
			r27 = fma(1.5151514795748182, r21, 0.9100000262260437)
			r28 = fma(1.5151514795748182, r21, 0.9100000262260437)
			r21 = (r24 * 0)
			r24 = fma(r22, 0.19148942106392508, 1.4099999666213989)
			r29 = fma(r22, 0.19148942106392508, 1.4099999666213989)
			r30 = fma(r22, 0.19148942106392508, 1.4099999666213989)
			r22 = (0.0 - r23)
			r23 = (r22 + r15)
			r22 = (r3 >= 0)
			r15 = (r22 and 1.0 or 0.0)
			r22 = (r21 * 0.5)
			r31 = (r22 * 0)
			r22 = (r21 * 0.5)
			r32 = (r22 * (-1))
			r22 = (0.0 - r25)
			r25 = (r22 + r10)
			r22 = (r21 * 0.5)
			r21 = (r22 * 0)
			r22 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r33 = A.LocalPosAttr[3]
			r34 = (r3 >= 0.20000000298023224)
			r35 = (r34 and 1.0 or 0.0)
			r34 = fma(r7, r16, r31)
			r16 = fma(r15, 0, 0)
			r31 = fma(r15, 0, 0)
			r36 = fma(r15, 0, 0)
			r37 = (0.0 - r35)
			r38 = fma(r15, r37, r15)
			r15 = (r12 * 0)
			r12 = (r11 * 0)
			r11 = (r8 * 0)
			r8 = (r23 * 0)
			r23 = fma(r19, r38, r31)
			r31 = fma(r7, r9, r32)
			r9 = fma(r18, r38, r16)
			r18 = fma(r7, r17, r21)
			r17 = fma(r20, r38, r36)
			r36 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r38 = A.InitRotateAttr[3]
			r7 = (r3 >= 0.52999997138977051)
			r21 = (r7 and 1.0 or 0.0)
			r7 = (r3 >= 1)
			r3 = (r7 and 1.0 or 0.0)
			r7 = fma(r34, r14, r22)
			r22 = fma(r31, r14, r10)
			r10 = fma(r18, r14, r33)
			r33 = (r25 * 0)
			r25 = (0.0 - r21)
			r18 = fma(r35, r25, r35)
			r35 = (r13 * 0)
			r13 = (r7 * D[4][1])
			r25 = (r7 * D[5][1])
			r14 = (r7 * D[6][1])
			r7 = fma(r26, r18, r9)
			r9 = fma(r22, D[4][2], r13)
			r13 = fma(r22, D[5][2], r25)
			r25 = fma(r22, D[6][2], r14)
			r14 = (0.0 - r3)
			r22 = fma(r21, r14, r21)
			r14 = fma(r27, r18, r23)
			r27 = fma(r28, r18, r17)
			r18 = fma(r10, D[4][3], r9)
			r9 = fma(r10, D[5][3], r13)
			r13 = fma(r10, D[6][3], r25)
			r25 = (r8 * r36)
			r10 = fma(r29, r22, r14)
			r29 = (r33 * r20)
			K[22] = (r18 + D[4][4])
			K[24] = (r9 + D[5][4])
			K[25] = (r13 + D[6][4])
			r13 = fma(r25, (-2.0), r36)
			r25 = A.ScaleAttr[2]
			r36 = (r35 * r38)
			r9 = fma(r29, (-2.0), r20)
			r29 = (0.0 - K[22])
			r20 = (r29 + W[17][1])
			r29 = (0.0 - K[24])
			r18 = (r29 + W[17][2])
			r29 = (0.0 - K[25])
			r14 = (r29 + W[17][3])
			r29 = fma(r15, 2.0, 0)
			r15 = fma(r36, (-2.0), r38)
			r38 = fma(r12, 2.0, 0)
			r12 = (r20 * r20)
			r36 = fma(r11, 2.0, 0)
			r11 = fma(r24, r22, r7)
			r7 = (r29 * r33)
			r33 = A.ScaleAttr[3]
			r24 = fma(r30, r22, r27)
			r22 = (r4 + (-0.5))
			r4 = fma(r18, r18, r12)
			r12 = (r38 * r8)
			r8 = (r36 * r35)
			r35 = (r5 + (-0.5))
			r5 = (r2 + (-0.5))
			r2 = fma(r7, (-2.0), r29)
			r29 = fma(r14, r14, r4)
			r4 = fma(r3, 1.5, r11)
			r11 = rsq(r29)
			r29 = fma(r3, 1.5, r10)
			r10 = fma(r3, 1.5, r24)
			r3 = fma(r12, (-2.0), r38)
			r12 = fma(r8, (-2.0), r36)
			r8 = fma(r22, 0, r13)
			r13 = fma(r35, 0, r9)
			r35 = fma(r5, 0, r15)
			r5 = (r6 * r4)
			r6 = (r29 * r25)
			K[16] = (r14 * r11)
			K[19] = (r20 * r11)
			K[14] = (r18 * r11)
			r18 = (r10 * r33)
			r10 = fma(r3, r1, r8)
			r8 = fma(r2, r1, r13)
			r13 = (0.0 - W[1][2])
			r2 = (K[16] * r13)
			r13 = (0.0 - W[1][3])
			r3 = (K[19] * r13)
			r13 = fma(r12, r1, r35)
			K[18] = (r5 * D[3][2])
			r5 = (0.0 - W[1][1])
			r1 = (K[14] * r5)
			r5 = (0.0 - W[1][3])
			r12 = (0.0 - r2)
			r2 = fma(K[14], r5, r12)
			r12 = cos(r10)
			r5 = (0.0 - W[1][1])
			r35 = (0.0 - r3)
			r3 = fma(K[16], r5, r35)
			r5 = sin(r10)
			K[10] = (r6 * D[3][3])
			r6 = cos(r13)
			r10 = sin(r13)
			r13 = (r2 * r2)
			r35 = cos(r8)
			r33 = (0.0 - W[1][2])
			r11 = (0.0 - r1)
			r1 = fma(K[19], r33, r11)
			r33 = sin(r8)
			K[17] = (r18 * D[3][4])
			r18 = fma(r3, r3, r13)
			K[20] = (r6 * r12)
			K[23] = (0.0 - r10)
			r13 = fma(r1, r1, r18)
			r18 = (r12 * r35)
			r8 = rsq(r13)
			r13 = (r5 * r35)
			K[21] = (r6 * r35)
			r35 = (r5 * r33)
			r11 = (r12 * r33)
			K[30] = (r6 * r5)
			K[7] = (r6 * r33)
			K[26] = fma(r10, r18, r35)
			r33 = (0.0 - r11)
			K[28] = fma(r10, r13, r33)
			K[11] = (r3 * r8)
			r3 = (0.0 - r13)
			K[12] = fma(r10, r11, r3)
			K[8] = (r1 * r8)
			K[9] = (r2 * r8)
			r8 = (K[16] * K[11])
			K[15] = fma(r10, r35, r18)
			r18 = (K[19] * K[8])
			r35 = (0.0 - r8)
			K[13] = fma(K[14], K[8], r35)
			r35 = (K[14] * K[9])
			r8 = (0.0 - r18)
			K[27] = fma(K[16], K[9], r8)
			r8 = (0.0 - r35)
			K[29] = fma(K[19], K[11], r8)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[10] * r8)
			r8 = (K[18] * r6)
			r6 = (K[17] * r7)
			r7 = (r5 * K[23])
			r9 = (r5 * K[20])
			r10 = fma(r8, K[21], r7)
			r7 = (r5 * K[30])
			r5 = fma(r8, K[26], r9)
			r9 = fma(K[7], r6, r10)
			r10 = fma(r8, K[28], r7)
			r8 = fma(K[12], r6, r5)
			r5 = (K[9] * r9)
			r7 = (K[8] * r9)
			r11 = fma(K[15], r6, r10)
			r6 = (K[11] * r9)
			r9 = fma(K[13], r8, r5)
			r5 = fma(K[27], r8, r6)
			r6 = fma(K[19], r11, r9)
			r9 = fma(K[29], r8, r7)
			r7 = fma(K[14], r11, r5)
			r5 = (0.0 + r6)
			r6 = fma(K[16], r11, r9)
			r9 = (0.0 + r7)
			r7 = (K[22] + r5)
			r5 = (0.0 + r6)
			r6 = (K[24] + r9)
			r9 = (r7 * W[0][1])
			r11 = (r7 * W[1][1])
			r8 = (r7 * W[2][1])
			r10 = (K[25] + r5)
			r5 = (r7 * W[9][1])
			r12 = fma(r6, W[0][2], r9)
			r9 = fma(r6, W[1][2], r11)
			r11 = fma(r6, W[2][2], r8)
			r8 = (r7 * W[3][1])
			r13 = (r7 * W[8][1])
			r14 = fma(r6, W[9][2], r5)
			r5 = fma(r10, W[0][3], r12)
			r12 = fma(r10, W[1][3], r9)
			r9 = fma(r10, W[2][3], r11)
			r11 = fma(r10, W[9][3], r14)
			r14 = (r5 + W[0][4])
			r5 = fma(r6, W[3][2], r8)
			r8 = (r12 + W[1][4])
			r12 = (r9 + W[2][4])
			r9 = (r7 * W[11][1])
			r7 = (r14 * W[7][1])
			r15 = fma(r10, W[3][3], r5)
			r5 = (r14 * W[6][1])
			r14 = (r12 + 0.30000001192092896)
			r12 = fma(r6, W[11][2], r9)
			r9 = fma(r8, W[7][2], r7)
			r7 = (r15 + W[3][4])
			r15 = fma(r8, W[6][2], r5)
			r5 = fma(r10, W[11][3], r12)
			r12 = fma(r14, W[7][3], r9)
			r9 = fma(r14, W[6][3], r15)
			r15 = fma(r6, W[8][2], r13)
			r13 = (r5 + W[11][4])
			r5 = fma(r7, W[7][4], r12)
			r12 = (1.0 / r5)
			r5 = fma(r7, W[6][4], r9)
			r9 = fma(r10, W[8][3], r15)
			r15 = (r11 + W[9][4])
			r11 = (r5 * r12)
			r12 = (r9 + W[8][4])
			r9 = (r11 * r13)
			r2 = r12
			r3 = r15
			r1 = r9
			r4 = r13
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

