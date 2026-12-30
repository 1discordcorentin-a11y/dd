-- oink.industries
-- lua source: lua/zarev/vp/za0188/ew0188_1_bullet__main_s_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			r2 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r9 = A.RandomAttr[3]
			r10 = (r4 + r5)
			r11 = (r4 * 2.0)
			r12 = (r2 * D[6][1])
			r13 = floor(r11)
			r11 = (r2 * D[4][1])
			r14 = (r2 * D[5][1])
			r2 = fma(r10, 0.5, (-0.5))
			r10 = (r5 + r9)
			r15 = (r4 + r9)
			r16 = fma(r7, D[6][2], r12)
			r12 = fma(r7, D[4][2], r11)
			r11 = fma(r7, D[5][2], r14)
			r7 = fma(r10, 0.5, (-0.5))
			r10 = fma(r15, 0.5, (-0.5))
			r15 = fma(r8, D[6][3], r16)
			r16 = (r13 < 0.0)
			r14 = (r16 and 1.0 or 0.0)
			r16 = (r13 > 0.0)
			r13 = (r16 and 1.0 or 0.0)
			r16 = (r3 + 0)
			r17 = (r3 + (-0.10999999940395355))
			r18 = (0.0 - r14)
			r14 = (r18 + r13)
			r18 = fma(r8, D[4][3], r12)
			r12 = (r3 + (-0.2199999988079071))
			r13 = fma(r8, D[5][3], r11)
			r8 = fma(5.1818176030127434, r16, 1.5099999904632568)
			r11 = fma(5.1818176030127434, r16, 1.5099999904632568)
			r19 = fma(3.5454555183402814, r17, 2.0799999237060547)
			r20 = fma(3.5454555183402814, r17, 2.0799999237060547)
			r21 = fma(1.3750002095475842, r12, 2.4700000286102295)
			r22 = (r5 * 2.0)
			r23 = fma(1.3750002095475842, r12, 2.4700000286102295)
			r24 = floor(r22)
			r22 = (r9 * 2.0)
			r25 = fma(5.1818176030127434, r16, 1.5099999904632568)
			r16 = floor(r22)
			r22 = (r3 >= 0)
			r26 = (r22 and 1.0 or 0.0)
			r22 = fma(1.3750002095475842, r12, 2.4700000286102295)
			r12 = (r7 * 0)
			r7 = (r3 >= 0.10999999940395355)
			r27 = (r7 and 1.0 or 0.0)
			r7 = fma(3.5454555183402814, r17, 2.0799999237060547)
			r17 = (r10 * 0)
			r10 = fma(r26, (-1.5099999904632568), 1.5099999904632568)
			r28 = fma(r26, (-1.5099999904632568), 1.5099999904632568)
			r29 = (r3 + (-0.37999999523162842))
			r30 = (r24 < 0.0)
			r31 = (r30 and 1.0 or 0.0)
			K[23] = (r18 + D[4][4])
			r18 = (r24 > 0.0)
			r24 = (r18 and 1.0 or 0.0)
			r18 = fma(r26, (-1.5099999904632568), 1.5099999904632568)
			r30 = (r16 < 0.0)
			r32 = (r30 and 1.0 or 0.0)
			r30 = (0.0 - r26)
			r33 = fma(r27, r30, r26)
			r30 = (r16 > 0.0)
			r16 = (r30 and 1.0 or 0.0)
			r30 = fma(0.35483875309391366, r29, 2.690000057220459)
			r26 = (0.0 - r31)
			r31 = (r26 + r24)
			r24 = fma(0.35483875309391366, r29, 2.690000057220459)
			r26 = (r3 >= 0.2199999988079071)
			r34 = (r26 and 1.0 or 0.0)
			r26 = fma(0.35483875309391366, r29, 2.690000057220459)
			r29 = (0.0 - r32)
			r32 = (r29 + r16)
			r16 = fma(r8, r33, r18)
			r18 = (r2 * 0)
			r2 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r35 = (r3 >= 0.37999999523162842)
			r36 = (r35 and 1.0 or 0.0)
			r35 = (0.0 - r34)
			r37 = fma(r27, r35, r27)
			r27 = (r31 * 0)
			K[20] = (r13 + D[5][4])
			r13 = fma(r12, 2.0, 0)
			r12 = fma(r17, 2.0, 0)
			r17 = fma(r11, r33, r28)
			r11 = fma(r25, r33, r10)
			r25 = fma(r18, 2.0, 0)
			r18 = fma(r7, r37, r16)
			r7 = (0.0 - r36)
			r16 = fma(r34, r7, r34)
			r34 = (r32 * 0)
			r32 = fma(r19, r37, r17)
			r17 = fma(r20, r37, r11)
			r11 = (r14 * 0)
			r14 = (r25 * r27)
			r37 = fma(r21, r16, r18)
			r21 = A.ScaleAttr[3]
			r18 = (r13 * r34)
			r20 = fma(r22, r16, r32)
			r32 = A.ScaleAttr[2]
			r22 = fma(r23, r16, r17)
			r17 = (r27 * r2)
			r27 = (r12 * r11)
			r23 = (r3 >= 1)
			r3 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - K[23])
			r16 = (r23 + W[17][1])
			r23 = (r11 * r29)
			r11 = fma(r17, (-2.0), r2)
			r2 = fma(r27, (-2.0), r12)
			K[19] = (r15 + D[6][4])
			r15 = (0.0 - K[20])
			r27 = (r15 + W[17][2])
			r15 = (r16 * r16)
			r12 = (0.0 - r3)
			r17 = fma(r36, r12, r36)
			r36 = fma(r18, (-2.0), r13)
			r13 = fma(r23, (-2.0), r29)
			r23 = (r34 * r8)
			r34 = (0.0 - K[19])
			r29 = (r34 + W[17][3])
			r34 = fma(r27, r27, r15)
			r15 = fma(r30, r17, r37)
			r30 = fma(r24, r17, r20)
			r20 = fma(r23, (-2.0), r8)
			r23 = fma(r29, r29, r34)
			r34 = (r9 + (-0.5))
			r9 = rsq(r23)
			r23 = fma(r3, 2.9100000858306885, r15)
			r15 = (r4 + (-0.5))
			r4 = fma(r3, 2.9100000858306885, r30)
			r30 = fma(r26, r17, r22)
			r17 = fma(r34, 6.2831854820251465, r13)
			r13 = (r5 + (-0.5))
			r5 = (r6 * r23)
			r23 = fma(r14, (-2.0), r25)
			r25 = fma(r15, 0, r11)
			r15 = (r4 * r32)
			r4 = fma(r13, 0, r20)
			K[29] = (r5 * D[3][2])
			K[24] = (r29 * r9)
			r29 = fma(r2, r1, r17)
			r2 = fma(r23, r1, r25)
			K[10] = (r15 * D[3][3])
			r15 = fma(r36, r1, r4)
			K[9] = (r16 * r9)
			K[8] = (r27 * r9)
			r27 = (0.0 - W[1][2])
			r9 = (K[24] * r27)
			r27 = fma(r3, 2.9100000858306885, r30)
			r30 = A.LocalDiffAttr[1]
			r3 = A.LocalDiffAttr[2]
			r16 = A.LocalDiffAttr[3]
			r4 = (0.0 - W[1][3])
			r1 = (K[9] * r4)
			r4 = cos(r15)
			r36 = (0.0 - W[1][3])
			r25 = (0.0 - r9)
			r9 = fma(K[8], r36, r25)
			r36 = (r27 * r21)
			r27 = sin(r15)
			r15 = (0.0 - W[1][1])
			r21 = (K[8] * r15)
			r15 = (0.0 - W[1][1])
			r25 = (0.0 - r1)
			r1 = fma(K[24], r15, r25)
			r15 = cos(r29)
			r25 = (r9 * r9)
			K[27] = sin(r29)
			K[30] = (r36 * D[3][4])
			r36 = (0.0 - W[1][2])
			r29 = (0.0 - r21)
			r21 = fma(K[9], r36, r29)
			r29 = cos(r2)
			r36 = fma(r1, r1, r25)
			r25 = sin(r2)
			r2 = fma(r21, r21, r36)
			r36 = rsq(r2)
			K[18] = (r15 * r4)
			K[15] = (r15 * r27)
			r2 = (r29 * r4)
			K[13] = (r15 * r29)
			r23 = (r25 * r4)
			r4 = (r25 * r27)
			K[28] = (r15 * r25)
			r15 = (r29 * r27)
			r29 = (r30 * D[6][1])
			K[21] = fma(r2, K[27], r4)
			K[22] = (r1 * r36)
			r1 = (0.0 - r15)
			K[33] = fma(K[27], r23, r1)
			K[7] = fma(K[27], r4, r2)
			K[31] = (r9 * r36)
			K[32] = (r21 * r36)
			r36 = (r30 * D[5][1])
			r21 = (r30 * D[4][1])
			r30 = fma(r3, D[6][2], r29)
			r29 = (0.0 - r23)
			K[12] = fma(K[27], r15, r29)
			r29 = (K[24] * K[22])
			r15 = (K[8] * K[31])
			r23 = (K[9] * K[32])
			r9 = (0.0 - r29)
			K[14] = fma(K[8], K[32], r9)
			r9 = (0.0 - r15)
			K[26] = fma(K[9], K[22], r9)
			r9 = (0.0 - r23)
			K[11] = fma(K[24], K[31], r9)
			r9 = fma(r3, D[5][2], r36)
			r36 = fma(r3, D[4][2], r21)
			r3 = fma(r16, D[6][3], r30)
			r30 = fma(r16, D[5][3], r9)
			r9 = fma(r16, D[4][3], r36)
			K[16] = (0.0 + r3)
			K[17] = (0.0 + r9)
			K[25] = (0.0 + r30)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[29] * r8)
			r8 = (K[10] * r5)
			r5 = (K[30] * r7)
			r7 = (0.0 - r8)
			r9 = (K[27] * r7)
			r7 = (K[13] * r8)
			r10 = fma(K[18], r6, r9)
			r9 = (K[28] * r8)
			r8 = fma(K[21], r6, r7)
			r7 = fma(K[15], r5, r10)
			r10 = fma(K[33], r6, r9)
			r9 = fma(K[12], r5, r8)
			r8 = (K[31] * r7)
			r6 = (K[32] * r7)
			r11 = (K[22] * r7)
			r7 = fma(K[7], r5, r10)
			r10 = fma(K[14], r9, r8)
			r8 = fma(K[26], r9, r6)
			r6 = fma(K[11], r9, r11)
			r9 = nz
			r11 = fma(K[9], r7, r10)
			r10 = fma(K[8], r7, r6)
			r6 = (0.0 + r11)
			r11 = fma(K[24], r7, r8)
			r7 = (0.0 + r10)
			r10 = (r6 * r6)
			r8 = (0.0 + r11)
			r11 = fma(r7, r7, r10)
			r10 = fma(r8, r8, r11)
			r11 = sqrt(r10)
			r5 = (r11 > 0.0)
			r11 = (K[23] + r6)
			r12 = (K[20] + r7)
			r13 = (K[19] + r8)
			r14 = r7
			r15 = r9
			r9 = r6
			r16 = r11
			r17 = r12
			r18 = r13
			if r5 then
				r5 = (K[17] * K[17])
				r19 = rsq(r10)
				r10 = (K[16] + 9.99999997E-07)
				r20 = (0.0 < D[2][4])
				r21 = fma(K[25], K[25], r5)
				r5 = fma(r10, r10, r21)
				r22 = (r6 * r19)
				r6 = sqrt(r5)
				r23 = (r7 * r19)
				r7 = r21
				if r20 then
					r7 = D[2][4]
				end
				r21 = (r8 * r19)
				r8 = r7
				if r20 then
					r19 = (1.0 / r7)
					r8 = r19
				end
				r19 = (r6 > 0.0)
				if r20 then
					r6 = (K[17] * r8)
					r14 = r6
				end
				r6 = r14
				if r20 then
					r14 = (K[25] * r8)
					r15 = r14
				end
				r14 = r15
				if r20 then
					r15 = (r10 * r8)
					r9 = r15
				end
				r15 = r9
				if (not r20) then
					r20 = (K[17] * K[17])
					r9 = A.LocalVecAttr[1]
					r8 = A.LocalVecAttr[2]
					r7 = A.LocalVecAttr[3]
					r24 = fma(K[25], K[25], r20)
					r20 = A.ScaleAttr[4]
					r25 = fma(r10, r10, r24)
					r24 = rsq(r25)
					r25 = (r9 * r9)
					r9 = (r10 * r24)
					r26 = fma(r8, r8, r25)
					r8 = (K[17] * r24)
					r25 = fma(r7, r7, r26)
					r7 = (K[25] * r24)
					r24 = sqrt(r25)
					r25 = (r8 * r24)
					r8 = (r7 * r24)
					r7 = (r9 * r24)
					r24 = (r25 * r20)
					r25 = (r8 * r20)
					r8 = (r7 * r20)
					r14 = r25
					r6 = r24
					r15 = r8
				end
				if r19 then
					r19 = (r14 * 3)
					r14 = rsq(r5)
					r5 = (K[17] * r14)
					r8 = (K[25] * r14)
					r24 = (r10 * r14)
					r14 = (r6 * 3)
					r6 = (r15 * 3)
					r15 = (r5 * r22)
					r5 = fma(r8, r23, r15)
					r15 = fma(r24, r21, r5)
					r5 = fma(r15, r14, r11)
					r14 = fma(r15, r19, r12)
					r12 = fma(r15, r6, r13)
					r16 = r5
					r17 = r14
					r18 = r12
				end
			end
			r12 = (r16 * W[0][1])
			r14 = (r16 * W[1][1])
			r5 = (r16 * W[2][1])
			r13 = (r16 * W[9][1])
			r15 = fma(r17, W[0][2], r12)
			r12 = fma(r17, W[1][2], r14)
			r14 = fma(r17, W[2][2], r5)
			r5 = (r16 * W[3][1])
			r6 = fma(r17, W[9][2], r13)
			r13 = fma(r18, W[0][3], r15)
			r15 = fma(r18, W[1][3], r12)
			r12 = fma(r18, W[2][3], r14)
			r14 = fma(r17, W[3][2], r5)
			r5 = fma(r18, W[9][3], r6)
			r6 = (r13 + W[0][4])
			r13 = (r15 + W[1][4])
			r15 = (r12 + W[2][4])
			r12 = fma(r18, W[3][3], r14)
			r14 = (r16 * W[11][1])
			r19 = (r16 * W[8][1])
			r16 = (r6 * W[7][1])
			r11 = (r6 * W[6][1])
			r6 = (r15 + 0.30000001192092896)
			r15 = (r12 + W[3][4])
			r12 = fma(r17, W[11][2], r14)
			r14 = fma(r17, W[8][2], r19)
			r17 = fma(r13, W[7][2], r16)
			r16 = fma(r13, W[6][2], r11)
			r11 = (r5 + W[9][4])
			r5 = fma(r18, W[11][3], r12)
			r12 = fma(r18, W[8][3], r14)
			r18 = fma(r6, W[7][3], r17)
			r17 = fma(r6, W[6][3], r16)
			r16 = (r5 + W[11][4])
			r5 = (r12 + W[8][4])
			r12 = fma(r15, W[7][4], r18)
			r18 = fma(r15, W[6][4], r17)
			r17 = (1.0 / r12)
			r12 = (r18 * r17)
			r17 = (r12 * r16)
			r4 = r5
			r2 = r11
			r1 = r17
			r3 = r16
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

