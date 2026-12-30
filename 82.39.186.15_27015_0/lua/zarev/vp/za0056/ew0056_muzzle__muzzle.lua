-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_muzzle__muzzle.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[12] = r5
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r9 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[22] = r10
			else
				K[22] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[13] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[29] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[12] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[27] = r2
			if (not r12) then
				K[27] = 0
			end
			if (not r12) then
				K[29] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[20] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[28] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[25] = r2
			else
				K[25] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[20] = r2
			end
			if (not r9) then
				K[28] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = (r4 * 2.0)
			r13 = floor(r2)
			r2 = A.RandomAttr[3]
			r12 = (r13 < 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = (r9 * 2.0)
			r8 = (r13 > 0.0)
			r13 = (r8 and 1.0 or 0.0)
			r8 = floor(r12)
			r12 = (0.0 - r11)
			r11 = (r12 + r13)
			r13 = (r3 + (-0.070000000298023224))
			r12 = (r3 + (-0.28999999165534973))
			r5 = (r2 * 2.0)
			r10 = fma(1.6666664735034575, r13, 1.190000057220459)
			r7 = floor(r5)
			r5 = fma(1.6666664735034575, r13, 1.190000057220459)
			r6 = fma(1.6666664735034575, r13, 1.190000057220459)
			r13 = (r3 + (-0.93999999761581421))
			r15 = (r3 + (-0.68000000715255737))
			r16 = (r3 + (-0.85000002384185791))
			r17 = (r8 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(0.30769230769230771, r12, 1.4700000286102295)
			r19 = (r8 > 0.0)
			r8 = (r19 and 1.0 or 0.0)
			r19 = fma(5.8333334989017844, r13, 1.9199999570846558)
			r20 = fma((-8.9999995032946458), r13, 1)
			r21 = fma(5.8333334989017844, r13, 1.9199999570846558)
			r13 = fma(0.30769230769230771, r12, 1.4700000286102295)
			r22 = fma(0.30769230769230771, r12, 1.4700000286102295)
			r12 = fma(0.94117618184603991, r15, 1.5900000333786011)
			r23 = fma((-1.47058809092302), r15, 1.5900000333786011)
			r24 = fma(0.94117618184603991, r15, 1.5900000333786011)
			r15 = fma(1.8888889624748917, r16, 1.75)
			r25 = fma((-3.7777792494978311), r16, 1.3400000333786011)
			r26 = fma(1.8888889624748917, r16, 1.75)
			r16 = (0.0 - r18)
			r18 = (r16 + r8)
			r16 = (r4 + r9)
			r8 = (r9 + r2)
			r27 = (r4 + r2)
			r28 = (r3 + 0)
			r29 = fma(r16, 0.5, (-0.5))
			r16 = fma(r8, 0.5, (-0.5))
			r8 = fma(r27, 0.5, (-0.5))
			r27 = fma(r28, 2.7142865201648365, 1)
			r30 = fma(r28, 2.7142865201648365, 1)
			r31 = fma(r28, 2.7142865201648365, 1)
			r28 = (r3 + (-0.15999999642372131))
			r32 = (r7 < 0.0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (r29 * 0)
			r29 = (r7 > 0.0)
			r7 = (r29 and 1.0 or 0.0)
			r29 = (r16 * 0)
			r16 = (r8 * 0)
			r8 = fma(1, r28, 1.3400000333786011)
			r34 = fma(1, r28, 1.3400000333786011)
			r35 = fma(1, r28, 1.3400000333786011)
			r28 = (0.0 - r33)
			r33 = (r28 + r7)
			r7 = fma(r32, 2.0, 0)
			r32 = fma(r29, 2.0, 0)
			r29 = fma(r16, 2.0, 0)
			r16 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r37 = (r3 >= 0)
			r38 = (r37 and 1.0 or 0.0)
			r37 = (r18 * 0)
			r18 = (r3 >= 0.070000000298023224)
			r39 = (r18 and 1.0 or 0.0)
			r18 = fma(r38, (-1), 1)
			r40 = fma(r38, (-1), 1)
			r41 = fma(r38, (-1), 1)
			r42 = (0.0 - r39)
			r43 = fma(r38, r42, r38)
			r42 = (r3 >= 0.15999999642372131)
			r38 = (r42 and 1.0 or 0.0)
			r42 = fma(r27, r43, r18)
			r18 = (0.0 - r38)
			r27 = fma(r39, r18, r39)
			r39 = fma(r30, r43, r40)
			r40 = (r3 >= 0.28999999165534973)
			r30 = (r40 and 1.0 or 0.0)
			r40 = fma(r31, r43, r41)
			r41 = (r33 * 0)
			r33 = (r11 * 0)
			r11 = (r7 * r37)
			r43 = fma(r5, r27, r39)
			r5 = (0.0 - r30)
			r39 = fma(r38, r5, r38)
			r5 = (r37 * r16)
			r37 = (r3 >= 0.68000000715255737)
			r38 = (r37 and 1.0 or 0.0)
			r37 = fma(r6, r27, r40)
			r40 = fma(r10, r27, r42)
			r10 = fma(r34, r39, r43)
			r43 = (r32 * r41)
			r34 = fma(r5, (-2.0), r16)
			r16 = (0.0 - r38)
			r5 = fma(r30, r16, r30)
			r30 = fma(r35, r39, r37)
			r35 = (r3 >= 0.85000002384185791)
			r37 = (r35 and 1.0 or 0.0)
			r35 = (r29 * r33)
			r16 = fma(r8, r39, r40)
			r40 = (r33 * r36)
			r33 = fma(r11, (-2.0), r7)
			r11 = fma(r43, (-2.0), r32)
			r43 = fma(r13, r5, r10)
			r10 = (0.0 - r37)
			r13 = fma(r38, r10, r38)
			r38 = (r3 >= 0.93999999761581421)
			r10 = (r38 and 1.0 or 0.0)
			r38 = (r41 * r28)
			r41 = fma(r40, (-2.0), r36)
			r36 = fma(r17, r5, r16)
			r17 = A.ScaleAttr[2]
			r16 = (r2 + (-0.5))
			r2 = fma(r22, r5, r30)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r23, r13, r43)
			r23 = (0.0 - r10)
			r43 = fma(r37, r23, r37)
			r23 = fma(r38, (-2.0), r28)
			r28 = (r4 + (-0.5))
			r4 = fma(r16, 0, r41)
			r16 = fma(r12, r13, r36)
			r12 = fma(r24, r13, r2)
			r24 = fma(r25, r43, r22)
			r25 = (0.0 - r3)
			r22 = fma(r10, r25, r10)
			r25 = fma(r28, 0, r34)
			r34 = fma(r15, r43, r16)
			r15 = fma(r26, r43, r12)
			r43 = A.ScaleAttr[4]
			r26 = (r9 + (-0.5))
			r9 = fma(r20, r22, r24)
			r20 = fma(r33, r1, r25)
			r25 = A.ScaleAttr[3]
			r33 = fma(r19, r22, r34)
			r34 = fma(r21, r22, r15)
			r21 = fma(r26, 0, r23)
			r26 = fma(r3, 0.46000000834465027, r9)
			r9 = fma(r35, (-2.0), r29)
			r29 = (r1 + D[2][4])
			r35 = fma(r3, 2.2699999809265137, r33)
			r33 = fma(r3, 2.2699999809265137, r34)
			r34 = fma(r11, r1, r21)
			r21 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r23 = (r26 * r17)
			r26 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r15 = fma(r9, r1, r4)
			r9 = (r14 * r35)
			r35 = cos(r20)
			r14 = sin(r20)
			r20 = sin(r15)
			K[17] = (r23 * D[3][3])
			r23 = cos(r15)
			r15 = cos(r34)
			r1 = (r33 * r25)
			r33 = sin(r34)
			K[26] = (r9 * D[3][2])
			r9 = ((-0.074000599547213899) * r29)
			r34 = exp2(r9)
			r9 = fma((-19.495720694526682), r34, 19.495720694526682)
			r34 = (0.0 - r9)
			r9 = (r34 + r29)
			r34 = (r9 * 19.999995231629555)
			r9 = (r34 * 0)
			r34 = (r9 * 0)
			r25 = (r9 * (-1))
			r4 = (r9 * 0)
			r9 = ((-0.074000599547213899) * r29)
			r29 = exp2(r9)
			r9 = fma(r29, (-19.999995231629555), 19.999995231629555)
			r29 = fma(r9, r21, r34)
			K[9] = (r1 * D[3][4])
			K[8] = (r23 * r15)
			K[10] = (0.0 - r20)
			r1 = (r35 * r15)
			r21 = (r14 * r33)
			K[11] = (r23 * r35)
			r34 = (r35 * r33)
			r35 = (r14 * r15)
			K[14] = fma(r20, r1, r21)
			K[16] = (r23 * r33)
			K[18] = (r23 * r14)
			r23 = fma(r9, r11, r25)
			r11 = fma(r9, r3, r4)
			r3 = (0.0 - r35)
			K[21] = fma(r20, r34, r3)
			r3 = fma(r29, r43, r26)
			r29 = (0.0 - r34)
			K[24] = fma(r20, r35, r29)
			r29 = fma(r11, r43, r22)
			K[7] = fma(r20, r21, r1)
			r20 = fma(r23, r43, r17)
			r17 = (r3 * D[4][1])
			r43 = (r3 * D[6][1])
			r23 = (r3 * D[5][1])
			r3 = fma(r20, D[4][2], r17)
			r17 = fma(r20, D[5][2], r23)
			r23 = fma(r29, D[4][3], r3)
			r3 = fma(r20, D[6][2], r43)
			r43 = fma(r29, D[5][3], r17)
			K[23] = (r23 + D[4][4])
			r23 = fma(r29, D[6][3], r3)
			K[19] = (r43 + D[5][4])
			K[15] = (r23 + D[6][4])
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[17] * r8)
			r8 = (K[26] * r6)
			r6 = (r5 * K[10])
			r9 = (K[9] * r7)
			r7 = fma(r8, K[8], r6)
			r6 = (r5 * K[11])
			r10 = fma(r8, K[14], r6)
			r6 = fma(K[16], r9, r7)
			r7 = (r5 * K[18])
			r11 = fma(K[21], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[24], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[22])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[7], r9, r5)
			r5 = (r10 * K[30])
			r8 = fma(r7, K[13], r11)
			r11 = fma(0.0, r9, r12)
			r9 = (0.0 + r6)
			r6 = (r10 * K[12])
			r10 = fma(r7, K[29], r5)
			r5 = fma(r9, K[28], r8)
			r8 = (r11 + 1.0)
			r11 = fma(r7, K[27], r6)
			r6 = fma(r9, K[25], r10)
			r10 = fma(K[23], r8, r5)
			r5 = fma(r9, K[20], r11)
			r9 = fma(K[19], r8, r6)
			r6 = (r10 * W[0][1])
			r11 = (r10 * W[1][1])
			r7 = fma(K[15], r8, r5)
			r5 = (r10 * W[2][1])
			r8 = fma(r9, W[0][2], r6)
			r6 = fma(r9, W[1][2], r11)
			r11 = (r10 * W[3][1])
			r12 = (r10 * W[9][1])
			r13 = (r10 * W[8][1])
			r14 = fma(r9, W[2][2], r5)
			r5 = fma(r7, W[0][3], r8)
			r8 = fma(r7, W[1][3], r6)
			r6 = fma(r9, W[3][2], r11)
			r11 = fma(r9, W[9][2], r12)
			r12 = fma(r9, W[8][2], r13)
			r13 = fma(r7, W[2][3], r14)
			r14 = (r5 + W[0][4])
			r5 = (r8 + W[1][4])
			r8 = fma(r7, W[3][3], r6)
			r6 = fma(r7, W[9][3], r11)
			r11 = fma(r7, W[8][3], r12)
			r12 = (r13 + W[2][4])
			r13 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r8 + W[3][4])
			r8 = (r6 + W[9][4])
			r6 = (r11 + W[8][4])
			r3 = r8
			r8 = (r12 + 0)
			r2 = r6
			r6 = fma(r5, W[7][2], r13)
			r13 = fma(r5, W[6][2], r15)
			r15 = (r10 * W[11][1])
			r10 = fma(r8, W[7][3], r6)
			r6 = fma(r8, W[6][3], r13)
			r13 = fma(r9, W[11][2], r15)
			r15 = fma(r14, W[7][4], r10)
			r10 = fma(r14, W[6][4], r6)
			r14 = (1.0 / r15)
			r15 = fma(r7, W[11][3], r13)
			r13 = (r15 + W[11][4])
			r4 = r13
			r15 = (r10 * r14)
			r14 = (r15 * r13)
			r1 = r14
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

