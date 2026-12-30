-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_charge__fuchi.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r4)
			r8 = sqrt(r5)
			r9 = sqrt(r7)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			r9 = mn(0.0, r6)
			if r10 then
				r12 = rsq(r4)
				r4 = r12
			else
				r4 = 0
			end
			r12 = r4
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if r8 then
				r5 = rsq(r7)
				r7 = r5
			else
				r7 = 0
			end
			r5 = r7
			r7 = (r9 + (-0.0))
			r9 = clamp(r7, 0.0, 1.0)
			if (not r11) then
				r4 = 0
			end
			K[24] = r4
			if (not r8) then
				r5 = 0
			end
			K[18] = r5
			r7 = (r9 + r2)
			if r10 then
				r2 = (r12 * D[8][1])
				K[29] = r2
			else
				K[29] = 0
			end
			if r10 then
				r2 = (r12 * D[9][1])
				K[30] = r2
			else
				K[30] = 0
			end
			if r11 then
				r2 = (r4 * D[8][2])
				K[23] = r2
			else
				K[23] = 0
			end
			if r11 then
				r2 = (r4 * D[9][2])
				K[7] = r2
			else
				K[7] = 0
			end
			if r8 then
				r2 = (r5 * D[8][3])
				r9 = r2
			else
				r9 = 0
			end
			K[20] = r9
			if r8 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r4 * D[10][2])
				K[24] = r11
			end
			if r8 then
				r11 = (r5 * D[10][3])
				K[18] = r11
			end
			if (not r8) then
				K[20] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r6 + r8)
			r4 = (r8 + r11)
			r10 = (r6 + r11)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r4, 0.5, (-0.5))
			r4 = fma(r10, 0.5, (-0.5))
			r10 = (r6 * 2.0)
			r9 = floor(r10)
			r10 = (r8 * 2.0)
			r2 = floor(r10)
			r10 = (r11 * 2.0)
			r13 = floor(r10)
			r10 = (r9 < 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r15 = (r9 > 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = (r2 > 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.18000000715255737))
			r17 = (0.0 - r14)
			r14 = (r17 + r9)
			r9 = fma(r10, 1.9444444996339281, 1)
			r17 = (r2 < 0.0)
			r2 = (r17 and 1.0 or 0.0)
			r17 = fma(r10, 0.55555566593452299, 1)
			r18 = fma(r10, 1.9444444996339281, 1)
			r10 = (r3 + (-0.43000000715255737))
			r19 = fma(r15, 1.1999998092651367, 1.3500000238418579)
			r20 = (r13 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r15, 0.44783973693847656, 1.1000000238418579)
			r22 = (r13 > 0.0)
			r13 = (r22 and 1.0 or 0.0)
			r22 = fma(r15, 1.1999998092651367, 1.3500000238418579)
			r15 = fma(0.61403513725224468, r10, 1.6499999761581421)
			r23 = fma(0.50533341322447223, r10, 1.2119599580764771)
			r24 = fma(0.61403513725224468, r10, 1.6499999761581421)
			r10 = (0.0 - r2)
			r2 = (r10 + r16)
			r10 = (0.0 - r21)
			r21 = (r10 + r13)
			r10 = (r3 >= 0)
			r13 = (r10 and 1.0 or 0.0)
			r10 = (r3 >= 0.18000000715255737)
			r16 = (r10 and 1.0 or 0.0)
			r10 = (r1 * (-0.036525840746621956))
			r25 = fma(r13, (-1), 1)
			r26 = (r12 * 0)
			r12 = fma(r13, (-1), 1)
			r27 = fma(r13, (-1), 1)
			r28 = (r4 * 0)
			r4 = (0.0 - r16)
			r29 = fma(r13, r4, r13)
			r4 = (r5 * 0)
			r5 = exp2(r10)
			r10 = fma(r26, 2.0, 0)
			r26 = fma(r28, 2.0, 0)
			r28 = fma(r9, r29, r12)
			r9 = fma(r17, r29, r27)
			r17 = (r3 >= 0.43000000715255737)
			r27 = (r17 and 1.0 or 0.0)
			r17 = fma(r18, r29, r25)
			r29 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r12 = fma(r4, 2.0, 0)
			r4 = (0.0 - r27)
			r13 = fma(r16, r4, r16)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = fma(r5, (-40.000038147009036), 40.000038147009036)
			r5 = (r2 * 0)
			r2 = fma(r19, r13, r28)
			r28 = (0.0 - r3)
			r19 = fma(r27, r28, r27)
			r27 = fma(r20, r13, r9)
			r9 = A.ScaleAttr[2]
			r20 = fma(r22, r13, r17)
			r13 = (r14 * 0)
			r14 = (r10 * r5)
			r17 = fma(r15, r19, r2)
			r15 = A.ScaleAttr[3]
			r2 = fma(r23, r19, r27)
			r27 = (r1 + D[2][4])
			r1 = fma(r24, r19, r20)
			r20 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r23 = (r21 * 1)
			r21 = fma(r14, (-2.0), r10)
			r14 = (r5 * r29)
			r5 = (r26 * r13)
			r10 = (r27 * r27)
			r22 = (r13 * r25)
			r13 = (r12 * r23)
			r28 = (r23 * r18)
			r23 = fma(r14, (-2.0), r29)
			r29 = fma(r5, (-2.0), r26)
			r5 = (r10 * 0)
			r10 = fma(r13, (-2.0), r12)
			r12 = fma(r28, (-2.0), r18)
			r18 = fma(r22, (-2.0), r25)
			r22 = fma(r3, 2, r17)
			r17 = fma(r3, 1.5, r2)
			r2 = fma(r3, 2, r1)
			r1 = (r11 + (-0.5))
			r11 = (r5 * 0.5)
			r3 = (r11 * (-1))
			r11 = (r5 * 0.5)
			r25 = (r11 * 0)
			r11 = (r5 * 0.5)
			r5 = (r11 * 0)
			r11 = (r3 * K[7])
			r28 = (r3 * K[12])
			r13 = (r3 * K[30])
			r3 = (r6 + (-0.5))
			r6 = (r8 + (-0.5))
			r8 = fma(r1, 0, r18)
			r18 = fma(r5, K[23], r11)
			r11 = fma(r5, K[20], r28)
			r28 = fma(r5, K[29], r13)
			r13 = fma(r3, 0, r23)
			r3 = fma(r6, 6.2831854820251465, r12)
			r6 = fma(r29, r16, r8)
			r8 = fma(r10, r16, r3)
			r10 = fma(r21, r16, r13)
			r16 = (r17 * r9)
			r17 = fma(r25, K[27], r28)
			r28 = (r7 * r22)
			r7 = A.ScaleAttr[4]
			r22 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r13 = cos(r6)
			r3 = sin(r6)
			K[28] = (r16 * D[3][3])
			r16 = cos(r8)
			r6 = (r2 * r15)
			r15 = cos(r10)
			K[13] = (r28 * D[3][2])
			r28 = sin(r10)
			r10 = fma(r25, K[24], r18)
			r18 = sin(r8)
			r8 = fma(r25, K[18], r11)
			r25 = fma(r27, r20, r17)
			K[16] = (r6 * D[3][4])
			r6 = fma(r27, r24, r10)
			r10 = fma(r27, r19, r8)
			K[15] = (0.0 - r3)
			K[22] = (r13 * r16)
			K[26] = (r13 * r15)
			r27 = (r15 * r16)
			r19 = (r28 * r18)
			K[19] = (r13 * r18)
			r8 = (r15 * r18)
			r15 = (r28 * r16)
			K[8] = fma(r3, r27, r19)
			K[25] = (r13 * r28)
			r13 = fma(r25, r7, r22)
			r25 = (0.0 - r15)
			K[10] = fma(r3, r8, r25)
			r25 = (0.0 - r8)
			K[9] = fma(r3, r15, r25)
			r15 = fma(r10, r7, r21)
			r21 = fma(r6, r7, r9)
			K[14] = fma(r3, r19, r27)
			r3 = (r13 * D[4][1])
			r27 = (r13 * D[6][1])
			r19 = (r13 * D[5][1])
			r13 = fma(r21, D[4][2], r3)
			r3 = fma(r21, D[6][2], r27)
			r27 = fma(r21, D[5][2], r19)
			r19 = fma(r15, D[4][3], r13)
			r13 = fma(r15, D[5][3], r27)
			K[21] = (r19 + D[4][4])
			r19 = fma(r15, D[6][3], r3)
			K[17] = (r13 + D[5][4])
			K[11] = (r19 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-0.15000000596046448), r6)
			r6 = (K[28] * r5)
			r5 = (K[13] * r8)
			r8 = (r6 * K[15])
			r9 = (K[16] * r7)
			r7 = fma(r5, K[22], r8)
			r8 = (r6 * K[26])
			r10 = fma(K[19], r9, r7)
			r7 = fma(r5, K[8], r8)
			r8 = (r6 * K[25])
			r11 = (0.0 + r10)
			r10 = (0.0 * r6)
			r6 = fma(K[10], r9, r7)
			r7 = fma(r5, K[9], r8)
			r8 = (r11 * K[29])
			r12 = fma(0.0, r5, r10)
			r10 = (0.0 + r6)
			r6 = fma(K[14], r9, r7)
			r7 = (r11 * K[30])
			r5 = fma(r10, K[23], r8)
			r8 = (0.0 + r6)
			r6 = fma(0.0, r9, r12)
			r12 = (r11 * K[27])
			r11 = fma(r10, K[7], r7)
			r7 = fma(r8, K[20], r5)
			r5 = (r6 + 1.0)
			r6 = fma(r10, K[24], r12)
			r10 = fma(r8, K[12], r11)
			r11 = fma(K[21], r5, r7)
			r7 = fma(r8, K[18], r6)
			r8 = fma(K[17], r5, r10)
			r10 = (r11 * W[0][1])
			r6 = (r11 * W[1][1])
			r12 = fma(K[11], r5, r7)
			r7 = (r11 * W[2][1])
			r5 = (r11 * W[9][1])
			r9 = fma(r8, W[0][2], r10)
			r10 = fma(r8, W[1][2], r6)
			r6 = fma(r8, W[2][2], r7)
			r7 = (r11 * W[3][1])
			r13 = fma(r8, W[9][2], r5)
			r5 = fma(r12, W[0][3], r9)
			r9 = fma(r12, W[1][3], r10)
			r10 = fma(r12, W[2][3], r6)
			r6 = fma(r8, W[3][2], r7)
			r7 = fma(r12, W[9][3], r13)
			r13 = (r5 + W[0][4])
			r5 = (r9 + W[1][4])
			r9 = (r10 + W[2][4])
			r10 = fma(r12, W[3][3], r6)
			r6 = (r7 + W[9][4])
			r7 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r9 + 0)
			r9 = (r10 + W[3][4])
			r10 = fma(r5, W[7][2], r7)
			r7 = fma(r5, W[6][2], r14)
			r14 = (r11 * W[11][1])
			r5 = (r11 * W[8][1])
			r11 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r7)
			r13 = fma(r8, W[11][2], r14)
			r14 = fma(r8, W[8][2], r5)
			r8 = fma(r9, W[7][4], r11)
			r11 = fma(r9, W[6][4], r10)
			r10 = (1.0 / r8)
			r8 = fma(r12, W[11][3], r13)
			r13 = fma(r12, W[8][3], r14)
			r12 = (r8 + W[11][4])
			r8 = (r13 + W[8][4])
			r13 = (r11 * r10)
			r11 = (r13 * r12)
			r3 = r8
			r2 = r6
			r1 = r11
			r4 = r12
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

