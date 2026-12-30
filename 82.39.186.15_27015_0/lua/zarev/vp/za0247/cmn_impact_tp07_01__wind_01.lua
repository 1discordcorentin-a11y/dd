-- oink.industries
-- lua source: lua/zarev/vp/za0247/cmn_impact_tp07_01__wind_01.lua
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = A.RandomAttr[1]
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r2)
			r9 = sqrt(r6)
			r10 = sqrt(r8)
			r11 = (r5 > 0.0)
			r5 = (r9 > 0.0)
			r9 = (r10 > 0.0)
			r10 = mn(0.0, r7)
			if r11 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = r2
			if (not r11) then
				r12 = 0
			end
			K[27] = r12
			if r5 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if r9 then
				r6 = rsq(r8)
				r8 = r6
			else
				r8 = 0
			end
			r6 = r8
			r8 = (r10 + (-0.0))
			r10 = clamp(r8, 0.0, 1.0)
			if (not r5) then
				r2 = 0
			end
			K[10] = r2
			if (not r9) then
				r6 = 0
			end
			K[9] = r6
			r8 = (r10 + r4)
			if r11 then
				r4 = (r12 * D[8][1])
				K[29] = r4
			else
				K[29] = 0
			end
			if r11 then
				r4 = (r12 * D[9][1])
				K[8] = r4
			else
				K[8] = 0
			end
			if r5 then
				r4 = (r2 * D[8][2])
				K[23] = r4
			else
				K[23] = 0
			end
			if r5 then
				r4 = (r2 * D[9][2])
				K[28] = r4
			else
				K[28] = 0
			end
			if r9 then
				r4 = (r6 * D[8][3])
				r10 = r4
			else
				r10 = 0
			end
			K[24] = r10
			if r9 then
				r10 = (r6 * D[9][3])
				K[25] = r10
			else
				K[25] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[27] = r11
			end
			if r5 then
				r5 = (r2 * D[10][2])
				K[10] = r5
			end
			if r9 then
				r5 = (r6 * D[10][3])
				K[9] = r5
			end
			if (not r9) then
				K[24] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = (r7 * 2.0)
			r5 = floor(r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r2 = (r3 + 0)
			r11 = (r5 > 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r9 * 2.0)
			r10 = floor(r11)
			r11 = (r6 * 2.0)
			r4 = floor(r11)
			r11 = (r5 < 0.0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r10 < 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (r10 > 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.20000000298023224))
			r14 = (r4 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = fma(r2, 1.1000001266598682, 1)
			r16 = fma(r2, 1.1000001266598682, 1)
			r17 = fma(r2, 1.1000001266598682, 1)
			r2 = (0.0 - r13)
			r13 = (r2 + r10)
			r2 = fma(r11, 0.18749997089616943, 1.2200000286102295)
			r10 = (r7 + r9)
			r18 = (r9 + r6)
			r19 = (r7 + r6)
			r20 = (0.0 - r5)
			r5 = (r20 + r12)
			r20 = (r4 > 0.0)
			r4 = (r20 and 1.0 or 0.0)
			r20 = fma(r10, 0.5, (-0.5))
			r10 = (r3 >= 0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = fma(r18, 0.5, (-0.5))
			r18 = fma(r19, 0.5, (-0.5))
			r19 = fma(r11, 0.18749997089616943, 1.2200000286102295)
			r21 = fma(r11, 0.18749997089616943, 1.2200000286102295)
			r11 = (0.0 - r15)
			r15 = (r11 + r4)
			r11 = fma(r12, (-1), 1)
			r4 = (r3 >= 0.20000000298023224)
			r22 = (r4 and 1.0 or 0.0)
			r4 = (r20 * 0)
			r20 = (r10 * 0)
			r10 = (r18 * 0)
			r18 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = fma(r12, (-1), 1)
			r26 = fma(r12, (-1), 1)
			r27 = (0.0 - r22)
			r28 = fma(r12, r27, r12)
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = (r15 * 0)
			r15 = fma(r14, r28, r25)
			r25 = (0.0 - r3)
			r14 = fma(r22, r25, r22)
			r25 = fma(r16, r28, r26)
			r26 = fma(r4, 2.0, 0)
			r4 = fma(r20, 2.0, 0)
			r20 = (r13 * 0)
			r13 = (r5 * 0)
			r5 = fma(r2, r14, r15)
			r15 = fma(r19, r14, r25)
			r19 = A.ScaleAttr[2]
			r25 = fma(r17, r28, r11)
			r17 = (r4 * r12)
			r11 = (r26 * r20)
			r28 = fma(r10, 2.0, 0)
			r10 = (r20 * r18)
			r20 = (r13 * r24)
			r2 = (r12 * r23)
			r12 = fma(r11, (-2.0), r26)
			r26 = fma(r17, (-2.0), r4)
			r17 = fma(r21, r14, r25)
			r21 = A.ScaleAttr[4]
			r14 = fma(r10, (-2.0), r18)
			r10 = fma(r20, (-2.0), r24)
			r20 = (r6 + (-0.5))
			r6 = (r28 * r13)
			r13 = (r7 + (-0.5))
			r7 = fma(r2, (-2.0), r23)
			r23 = A.ScaleAttr[3]
			r2 = (r9 + (-0.5))
			r9 = fma(r20, 0, r10)
			r20 = fma(r6, (-2.0), r28)
			r28 = fma(r13, 0, r14)
			r14 = fma(r2, 0, r7)
			r2 = fma(r3, 1.3700000047683716, r15)
			r15 = (r1 + D[2][4])
			r7 = fma(r3, 1.3700000047683716, r5)
			r5 = fma(r3, 1.3700000047683716, r17)
			r3 = fma(r20, r1, r9)
			r9 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r13 = fma(r12, r1, r28)
			r12 = (r2 * r19)
			r19 = fma(r26, r1, r14)
			r1 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r2 = (r15 * r15)
			r28 = sin(r3)
			K[16] = (r12 * D[3][3])
			r12 = cos(r13)
			r6 = sin(r13)
			r13 = (r2 * 0.00014999999257270247)
			r2 = cos(r3)
			r3 = (r8 * r7)
			r7 = cos(r19)
			r8 = sin(r19)
			r19 = (r5 * r23)
			r23 = (r13 * 0.5)
			r5 = (r23 * 0)
			r23 = (r13 * 0.5)
			r10 = (r23 * 1)
			K[11] = (r3 * D[3][2])
			r3 = (r13 * 0.5)
			r13 = (r3 * 0)
			r3 = fma(r15, r9, r13)
			K[18] = (0.0 - r28)
			K[15] = (r2 * r7)
			K[14] = (r19 * D[3][4])
			K[17] = (r2 * r12)
			r19 = (r12 * r7)
			r9 = (r6 * r8)
			r13 = (r12 * r8)
			r12 = (r6 * r7)
			K[21] = fma(r28, r19, r9)
			K[20] = (r2 * r8)
			K[7] = (r2 * r6)
			r6 = fma(r15, r20, r5)
			r5 = fma(r15, r17, r10)
			r17 = (0.0 - r12)
			K[30] = fma(r28, r13, r17)
			r17 = fma(r3, r21, r1)
			r1 = (0.0 - r13)
			K[12] = fma(r28, r12, r1)
			K[13] = fma(r28, r9, r19)
			r28 = fma(r6, r21, r26)
			r6 = (r17 * D[4][1])
			r26 = (r17 * D[6][1])
			r19 = (r17 * D[5][1])
			r17 = fma(r5, r21, r14)
			r14 = fma(r28, D[4][2], r6)
			r6 = fma(r28, D[5][2], r19)
			r19 = fma(r17, D[4][3], r14)
			r14 = fma(r28, D[6][2], r26)
			r28 = fma(r17, D[5][3], r6)
			K[26] = (r19 + D[4][4])
			r19 = fma(r17, D[6][3], r14)
			K[22] = (r28 + D[5][4])
			K[19] = (r19 + D[6][4])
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
			r5 = (K[16] * r8)
			r8 = (K[11] * r6)
			r6 = (r5 * K[18])
			r9 = fma(r8, K[15], r6)
			r6 = (K[14] * r7)
			r7 = (r5 * K[17])
			r10 = fma(r8, K[21], r7)
			r7 = fma(K[20], r6, r9)
			r9 = (r5 * K[7])
			r11 = fma(K[30], r6, r10)
			r10 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[12], r9)
			r9 = (0.0 + r11)
			r11 = (r10 * K[29])
			r12 = fma(0.0, r8, r7)
			r8 = fma(K[13], r6, r5)
			r5 = fma(r9, K[23], r11)
			r11 = (r10 * K[8])
			r7 = fma(0.0, r6, r12)
			r6 = (0.0 + r8)
			r8 = (r10 * K[27])
			r10 = fma(r9, K[28], r11)
			r11 = fma(r6, K[24], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r9, K[10], r8)
			r8 = fma(r6, K[25], r10)
			r10 = fma(K[26], r5, r11)
			r11 = fma(r6, K[9], r7)
			r7 = fma(K[22], r5, r8)
			r8 = (r10 * W[0][1])
			r6 = (r10 * W[2][1])
			r9 = fma(K[19], r5, r11)
			r5 = (r10 * W[1][1])
			r11 = (r10 * W[9][1])
			r12 = fma(r7, W[0][2], r8)
			r8 = fma(r7, W[2][2], r6)
			r6 = fma(r7, W[1][2], r5)
			r5 = (r10 * W[3][1])
			r13 = fma(r7, W[9][2], r11)
			r11 = fma(r9, W[0][3], r12)
			r12 = fma(r9, W[2][3], r8)
			r8 = fma(r9, W[1][3], r6)
			r6 = fma(r7, W[3][2], r5)
			r5 = fma(r9, W[9][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[2][4])
			r12 = (r8 + W[1][4])
			r8 = fma(r9, W[3][3], r6)
			r6 = (r5 + W[9][4])
			r5 = (r13 * W[7][1])
			r14 = (r11 + (-0.10000000149011612))
			r11 = (r13 * W[6][1])
			r13 = (r8 + W[3][4])
			r8 = fma(r12, W[7][2], r5)
			r5 = fma(r12, W[6][2], r11)
			r11 = (r10 * W[11][1])
			r12 = (r10 * W[8][1])
			r10 = fma(r14, W[7][3], r8)
			r8 = fma(r14, W[6][3], r5)
			r5 = fma(r7, W[11][2], r11)
			r11 = fma(r7, W[8][2], r12)
			r7 = fma(r13, W[7][4], r10)
			r10 = (1.0 / r7)
			r7 = fma(r13, W[6][4], r8)
			r13 = fma(r9, W[11][3], r5)
			r5 = fma(r9, W[8][3], r11)
			r9 = (r13 + W[11][4])
			r13 = (r5 + W[8][4])
			r5 = (r7 * r10)
			r10 = (r5 * r9)
			r2 = r13
			r3 = r6
			r1 = r10
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

