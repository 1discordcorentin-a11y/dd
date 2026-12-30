-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_end__aura_loop_out.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r5 = (D[8][1] * D[8][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[8][3], D[8][3], r7)
			r7 = sqrt(r5)
			r9 = fma(D[9][3], D[9][3], r8)
			r8 = mn(0.0, r4)
			r10 = sqrt(r9)
			r11 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r11)
			r12 = (r8 + (-0.0))
			r8 = clamp(r12, 0.0, 1.0)
			r12 = (r7 > 0.0)
			r7 = (r8 + r2)
			r8 = (r10 > 0.0)
			r10 = (r6 > 0.0)
			r6 = D[10][3]
			if r12 then
				r2 = rsq(r5)
				r5 = r2
			else
				r5 = 0
			end
			r2 = r5
			if (not r12) then
				r2 = 0
			end
			K[25] = r2
			if r8 then
				r5 = rsq(r9)
				r9 = r5
			else
				r9 = 0
			end
			r5 = r9
			if r10 then
				r13 = rsq(r11)
				r6 = r13
			end
			r13 = r6
			if r12 then
				r6 = (r2 * D[8][1])
				K[15] = r6
			else
				K[15] = 0
			end
			if r12 then
				r6 = (r2 * D[9][1])
				K[30] = r6
			else
				K[30] = 0
			end
			if r8 then
				r6 = (r9 * D[8][2])
				r11 = r6
			else
				r11 = 0
			end
			K[29] = r11
			if r8 then
				r11 = (r9 * D[9][2])
				r6 = r11
			else
				r6 = 0
			end
			K[23] = r6
			if r12 then
				r12 = (r2 * D[10][1])
				K[25] = r12
			end
			if r8 then
				r12 = (r9 * D[10][2])
				r5 = r12
			end
			K[22] = r5
			if (not r8) then
				K[22] = 0
			end
			if (not r8) then
				K[23] = 0
			end
			if (not r8) then
				K[29] = 0
			end
			if (not r10) then
				r13 = 0
			end
			K[14] = r13
			if r10 then
				r8 = (r13 * D[8][3])
				K[10] = r8
			else
				K[10] = 0
			end
			if r10 then
				r8 = (r13 * D[9][3])
				K[7] = r8
			else
				K[7] = 0
			end
			if r10 then
				r10 = (r13 * D[10][3])
				K[14] = r10
			end
			r10 = (1.0 / r3)
			r3 = (r1 * r10)
			r10 = A.RandomAttr[2]
			r13 = (r4 * 2.0)
			r8 = floor(r13)
			r13 = A.RandomAttr[3]
			r5 = (r3 + 0)
			r12 = (r10 * 2.0)
			r9 = floor(r12)
			r12 = (r8 > 0.0)
			r2 = (r12 and 1.0 or 0.0)
			r12 = (r13 * 2.0)
			r6 = floor(r12)
			r12 = (r8 < 0.0)
			r8 = (r12 and 1.0 or 0.0)
			r12 = (r9 > 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.34999999403953552))
			r14 = (r9 < 0.0)
			r9 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r8)
			r8 = (r14 + r2)
			r14 = fma(r5, 0.57142837680115666, 1.2000000476837158)
			r2 = fma(r5, 0.57142837680115666, 1.2000000476837158)
			r15 = (r6 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r5, 0.57142837680115666, 1.2000000476837158)
			r5 = (r6 > 0.0)
			r6 = (r5 and 1.0 or 0.0)
			r5 = fma(0.10769238740029347, r12, 1.3999999761581421)
			r17 = fma(0.10769238740029347, r12, 1.3999999761581421)
			r18 = (r4 + r10)
			r19 = (r10 + r13)
			r20 = fma(0.10769238740029347, r12, 1.3999999761581421)
			r12 = (0.0 - r16)
			r16 = (r12 + r6)
			r6 = (r3 >= 0)
			r12 = (r6 and 1.0 or 0.0)
			r6 = (r3 >= 0.34999999403953552)
			r21 = (r6 and 1.0 or 0.0)
			r6 = fma(r18, 0.5, (-0.5))
			r18 = fma(r19, 0.5, (-0.5))
			r19 = (0.0 - r9)
			r9 = (r19 + r11)
			r11 = (r1 * (-0.029146317580716615))
			r19 = (r4 + r13)
			r22 = fma(r12, (-1.2000000476837158), 1.2000000476837158)
			r23 = fma(r12, (-1.2000000476837158), 1.2000000476837158)
			r24 = fma(r12, (-1.2000000476837158), 1.2000000476837158)
			r25 = (0.0 - r21)
			r26 = fma(r12, r25, r12)
			r25 = (r6 * 0)
			r6 = (r18 * 0.01745329238474369)
			r18 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r28 = fma(r19, 0.5, (-0.5))
			r19 = fma(r14, r26, r23)
			r23 = (r3 >= 1)
			r3 = (r23 and 1.0 or 0.0)
			r23 = fma(r2, r26, r22)
			r22 = (r28 * 0)
			r28 = fma(r25, 2.0, 0)
			r25 = fma(r6, 2.0, 0.034906584769487381)
			r6 = (r9 * 0)
			r9 = (0.0 - r3)
			r2 = fma(r21, r9, r21)
			r9 = (r16 * 0)
			r16 = fma(r22, 2.0, 0)
			r22 = (r8 * 0)
			r8 = exp2(r11)
			r11 = fma(r15, r26, r24)
			r15 = A.ScaleAttr[3]
			r26 = fma(r5, r2, r23)
			r5 = fma(r17, r2, r19)
			r19 = A.ScaleAttr[4]
			r17 = (r28 * r6)
			r23 = (r25 * r9)
			r24 = (r16 * r22)
			r21 = (r6 * r18)
			r6 = (r22 * r27)
			r22 = fma(r20, r2, r11)
			r2 = A.ScaleAttr[2]
			r11 = (r9 * r12)
			r9 = fma(r3, 1.4700000286102295, r26)
			r26 = fma(r3, 1.4700000286102295, r5)
			r5 = fma(r17, (-2.0), r28)
			r17 = fma(r23, (-2.0), r25)
			r25 = fma(r24, (-2.0), r16)
			r24 = fma(r21, (-2.0), r18)
			r21 = fma(r6, (-2.0), r27)
			r27 = (r4 + (-0.5))
			r4 = (r13 + (-0.5))
			r13 = fma(r11, (-2.0), r12)
			r11 = (r10 + (-0.5))
			r10 = fma(r8, (-50.000047683761295), 50.000047683761295)
			r8 = (r7 * r9)
			r7 = fma(r4, 0, r21)
			r4 = fma(r27, 0, r24)
			r27 = fma(r11, 6.2831854820251465, r13)
			r11 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r21 = (r1 + D[2][4])
			r1 = fma(r3, 1.4700000286102295, r22)
			r3 = fma(r25, r10, r7)
			r7 = fma(r5, r10, r4)
			r4 = fma(r17, r10, r27)
			r27 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r5 = (r26 * r2)
			r26 = (r1 * r15)
			r1 = (r21 * r21)
			r15 = sin(r3)
			K[26] = (r5 * D[3][3])
			r5 = cos(r3)
			r3 = cos(r7)
			r2 = (r1 * 0)
			r1 = sin(r7)
			r7 = cos(r4)
			K[21] = (r8 * D[3][2])
			r8 = sin(r4)
			r4 = (r2 * 0.5)
			r25 = (r4 * (-1))
			r4 = (r2 * 0.5)
			r22 = (r4 * 0)
			r4 = (r2 * 0.5)
			r2 = (r4 * 0)
			K[16] = (r26 * D[3][4])
			K[17] = (0.0 - r15)
			K[13] = (r5 * r7)
			K[12] = (r5 * r3)
			r26 = (r3 * r7)
			r4 = (r1 * r8)
			r9 = fma(r21, r11, r2)
			r11 = (r3 * r8)
			r3 = (r1 * r7)
			K[18] = (r5 * r8)
			r8 = fma(r21, r13, r25)
			K[20] = (r5 * r1)
			K[24] = fma(r15, r26, r4)
			r5 = (0.0 - r3)
			K[8] = fma(r15, r11, r5)
			r5 = fma(r8, r19, r17)
			r17 = (0.0 - r11)
			K[28] = fma(r15, r3, r17)
			r17 = fma(r9, r19, r27)
			r9 = fma(r21, r24, r22)
			K[9] = fma(r15, r4, r26)
			r26 = (r17 * D[4][1])
			r4 = fma(r9, r19, r10)
			r10 = (r17 * D[6][1])
			r9 = (r17 * D[5][1])
			r17 = fma(r5, D[4][2], r26)
			r26 = fma(r5, D[6][2], r10)
			r10 = fma(r5, D[5][2], r9)
			r9 = fma(r4, D[4][3], r17)
			r17 = fma(r4, D[5][3], r10)
			K[27] = (r9 + D[4][4])
			r9 = fma(r4, D[6][3], r26)
			K[19] = (r17 + D[5][4])
			K[11] = (r9 + D[6][4])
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[26] * r8)
			r8 = (K[21] * r6)
			r6 = (r5 * K[17])
			r9 = fma(r8, K[13], r6)
			r6 = (K[16] * r7)
			r7 = (r5 * K[12])
			r10 = fma(K[18], r6, r9)
			r9 = (r5 * K[20])
			r11 = fma(r8, K[24], r7)
			r7 = (0.0 + r10)
			r10 = (0.0 * r5)
			r5 = fma(r8, K[28], r9)
			r9 = fma(K[8], r6, r11)
			r11 = (r7 * K[15])
			r12 = fma(0.0, r8, r10)
			r8 = fma(K[9], r6, r5)
			r5 = (0.0 + r9)
			r9 = (r7 * K[30])
			r10 = (0.0 + r8)
			r8 = fma(r5, K[29], r11)
			r11 = fma(0.0, r6, r12)
			r12 = (r7 * K[25])
			r7 = fma(r5, K[23], r9)
			r9 = fma(r10, K[10], r8)
			r8 = (r11 + 1.0)
			r11 = fma(r5, K[22], r12)
			r12 = fma(r10, K[7], r7)
			r7 = fma(K[27], r8, r9)
			r9 = fma(r10, K[14], r11)
			r11 = fma(K[19], r8, r12)
			r12 = (r7 * W[0][1])
			r10 = (r7 * W[1][1])
			r5 = fma(K[11], r8, r9)
			r8 = (r7 * W[2][1])
			r9 = fma(r11, W[0][2], r12)
			r12 = fma(r11, W[1][2], r10)
			r10 = (r7 * W[3][1])
			r6 = (r7 * W[9][1])
			r13 = (r7 * W[8][1])
			r14 = fma(r11, W[2][2], r8)
			r8 = fma(r5, W[0][3], r9)
			r9 = fma(r5, W[1][3], r12)
			r12 = fma(r11, W[3][2], r10)
			r10 = fma(r11, W[9][2], r6)
			r6 = fma(r5, W[2][3], r14)
			r14 = (r8 + W[0][4])
			r8 = (r9 + W[1][4])
			r9 = fma(r5, W[3][3], r12)
			r12 = fma(r5, W[9][3], r10)
			r10 = (r6 + W[2][4])
			r6 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r9 + W[3][4])
			r9 = (r12 + W[9][4])
			r12 = (r10 + 0.20000000298023224)
			r4 = r9
			r9 = fma(r8, W[7][2], r6)
			r6 = fma(r8, W[6][2], r15)
			r8 = (r7 * W[11][1])
			r7 = fma(r12, W[7][3], r9)
			r9 = fma(r12, W[6][3], r6)
			r12 = fma(r11, W[11][2], r8)
			r8 = fma(r11, W[8][2], r13)
			r13 = fma(r14, W[7][4], r7)
			r7 = fma(r14, W[6][4], r9)
			r14 = (1.0 / r13)
			r13 = fma(r5, W[11][3], r12)
			r12 = fma(r5, W[8][3], r8)
			r5 = (r13 + W[11][4])
			r13 = (r12 + W[8][4])
			r3 = r5
			r12 = (r7 * r14)
			r2 = r13
			r13 = (r12 * r5)
			r1 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

