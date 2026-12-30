-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_charge__suke.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			r12 = r10
			r10 = r9
			if r11 then
				r13 = rsq(r7)
				r7 = r13
			else
				r7 = 0
			end
			r13 = mn(0.0, r4)
			r14 = r7
			if r6 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if (not r11) then
				r14 = 0
			end
			K[19] = r14
			if (not r11) then
				r12 = 0
			end
			K[24] = r12
			if r2 then
				r12 = rsq(r8)
				r8 = r12
			else
				r8 = 0
			end
			r12 = (r13 + (-0.0))
			r13 = clamp(r12, 0.0, 1.0)
			r12 = r8
			if r11 then
				r15 = (r14 * D[8][1])
				K[24] = r15
			end
			if r6 then
				r15 = (r5 * D[8][2])
				r16 = r15
			else
				r16 = 0
			end
			K[27] = r16
			if r6 then
				r16 = (r5 * D[9][2])
				r15 = r16
			else
				r15 = 0
			end
			K[23] = r15
			if r6 then
				r15 = (r5 * D[10][2])
				r7 = r15
			end
			K[10] = r7
			if (not r6) then
				K[10] = 0
			end
			r7 = (r13 + r9)
			if r11 then
				r13 = (r14 * D[9][1])
				r10 = r13
			end
			K[17] = r10
			if r11 then
				r10 = (r14 * D[10][1])
				K[19] = r10
			end
			if (not r11) then
				K[17] = 0
			end
			if (not r6) then
				K[23] = 0
			end
			if (not r6) then
				K[27] = 0
			end
			if r2 then
				r6 = (r8 * D[8][3])
				r11 = r6
			else
				r11 = 0
			end
			K[30] = r11
			if r2 then
				r11 = (r8 * D[9][3])
				r6 = r11
			else
				r6 = 0
			end
			K[29] = r6
			if r2 then
				r6 = (r8 * D[10][3])
				r12 = r6
			end
			K[16] = r12
			if (not r2) then
				K[16] = 0
			end
			if (not r2) then
				K[29] = 0
			end
			if (not r2) then
				K[30] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r12 = A.RandomAttr[3]
			r6 = (r4 + r2)
			r8 = (r4 * 2.0)
			r11 = (r2 + r12)
			r10 = (r4 + r12)
			r14 = fma(r6, 0.5, (-0.5))
			r6 = fma(r11, 0.5, (-0.5))
			r11 = fma(r10, 0.5, (-0.5))
			r10 = floor(r8)
			r8 = (r2 * 2.0)
			r13 = (r10 < 0.0)
			r9 = (r13 and 1.0 or 0.0)
			r13 = floor(r8)
			r8 = (r10 > 0.0)
			r10 = (r8 and 1.0 or 0.0)
			r8 = (r3 + 0)
			r15 = (0.0 - r9)
			r9 = (r15 + r10)
			r10 = (r3 + (-0.43000000715255737))
			r15 = (r12 * 2.0)
			r5 = (r3 + (-0.18000000715255737))
			r16 = floor(r15)
			r15 = fma(r8, 1.9444444996339281, 1)
			r17 = fma(r8, 0.55555566593452299, 1)
			r18 = fma(r8, 1.9444444996339281, 1)
			r8 = fma(0.50533341322447223, r10, 1.2119599580764771)
			r19 = fma(r5, 1.1999998092651367, 1.3500000238418579)
			r20 = (r13 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r5, 0.44783973693847656, 1.1000000238418579)
			r22 = fma(r5, 1.1999998092651367, 1.3500000238418579)
			r5 = (r13 > 0.0)
			r13 = (r5 and 1.0 or 0.0)
			r5 = fma(0.61403513725224468, r10, 1.6499999761581421)
			r23 = fma(0.61403513725224468, r10, 1.6499999761581421)
			r10 = (r16 < 0.0)
			r24 = (r10 and 1.0 or 0.0)
			r10 = (r16 > 0.0)
			r16 = (r10 and 1.0 or 0.0)
			r10 = (r1 * (-0.036525840746621956))
			r25 = (0.0 - r21)
			r21 = (r25 + r13)
			r25 = (r3 >= 0)
			r13 = (r25 and 1.0 or 0.0)
			r25 = (r6 * 0)
			r6 = (0.0 - r24)
			r24 = (r6 + r16)
			r16 = (r3 >= 0.18000000715255737)
			r6 = (r16 and 1.0 or 0.0)
			r16 = fma(r13, (-1), 1)
			r26 = exp2(r10)
			r10 = fma(r13, (-1), 1)
			r27 = fma(r13, (-1), 1)
			r28 = (r14 * 0)
			r14 = (0.0 - r6)
			r29 = fma(r13, r14, r13)
			r13 = fma(r25, 2.0, 0)
			r25 = (r11 * 0)
			r11 = (r21 * 0)
			r21 = (r3 >= 0.43000000715255737)
			r14 = (r21 and 1.0 or 0.0)
			r21 = fma(r28, 2.0, 0)
			r28 = fma(r15, r29, r16)
			r15 = fma(r17, r29, r10)
			r10 = fma(r25, 2.0, 0)
			r25 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r30 = fma(r18, r29, r27)
			r29 = (0.0 - r14)
			r18 = fma(r6, r29, r6)
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = fma(r26, (-40.000038147009036), 40.000038147009036)
			r26 = (r24 * 1)
			r24 = A.ScaleAttr[3]
			r6 = fma(r19, r18, r28)
			r28 = A.ScaleAttr[2]
			r19 = (0.0 - r3)
			r27 = fma(r14, r19, r14)
			r14 = fma(r20, r18, r15)
			r20 = A.ScaleAttr[4]
			r15 = fma(r22, r18, r30)
			r30 = fma(r5, r27, r6)
			r5 = (r9 * 0)
			r9 = (r1 + D[2][4])
			r1 = fma(r8, r27, r14)
			r14 = fma(r23, r27, r15)
			r15 = A.LocalVecAttr[1]
			r27 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r8 = (r21 * r11)
			r6 = (r26 * r17)
			r22 = (r10 * r5)
			r18 = (r11 * r25)
			r11 = (r5 * r16)
			r5 = fma(r3, 1.5, r1)
			r1 = fma(r8, (-2.0), r21)
			r21 = (r9 * r9)
			r8 = (r13 * r26)
			r26 = fma(r6, (-2.0), r17)
			r17 = fma(r22, (-2.0), r10)
			r10 = fma(r18, (-2.0), r25)
			r18 = fma(r11, (-2.0), r16)
			r16 = (r21 * 0)
			r21 = fma(r3, 2, r30)
			r30 = fma(r3, 2, r14)
			r14 = fma(r8, (-2.0), r13)
			r13 = (r16 * 0.5)
			r8 = (r13 * (-1))
			r13 = (r16 * 0.5)
			r3 = (r13 * 0)
			r13 = (r16 * 0.5)
			r16 = (r13 * 0)
			r13 = (r8 * K[23])
			r11 = (r8 * K[29])
			r25 = (r8 * K[17])
			r8 = (r4 + (-0.5))
			r4 = (r12 + (-0.5))
			r12 = (r2 + (-0.5))
			r2 = fma(r16, K[27], r13)
			r13 = fma(r16, K[30], r11)
			r11 = fma(r16, K[24], r25)
			r25 = fma(r8, 0, r10)
			r10 = fma(r4, 0, r18)
			r18 = fma(r12, 6.2831854820251465, r26)
			r26 = fma(r1, r29, r25)
			r1 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r4 = fma(r14, r29, r18)
			r14 = fma(r17, r29, r10)
			r29 = (r7 * r21)
			r21 = (r5 * r28)
			r5 = (r30 * r24)
			r30 = fma(r3, K[10], r2)
			r2 = fma(r3, K[19], r11)
			r11 = fma(r3, K[16], r13)
			K[14] = (r29 * D[3][2])
			r29 = cos(r26)
			K[15] = (r21 * D[3][3])
			r21 = cos(r4)
			r3 = sin(r26)
			r26 = fma(r9, r15, r2)
			r2 = sin(r4)
			r4 = fma(r9, r27, r30)
			r30 = cos(r14)
			r27 = fma(r9, r23, r11)
			r11 = sin(r14)
			K[18] = (r5 * D[3][4])
			r5 = fma(r26, r20, r1)
			r1 = fma(r4, r20, r25)
			r25 = (r29 * r21)
			r4 = (r3 * r21)
			r26 = (r3 * r2)
			K[20] = (r30 * r29)
			K[21] = (r30 * r21)
			K[22] = (0.0 - r11)
			r21 = (r29 * r2)
			K[7] = (r30 * r3)
			K[8] = fma(r11, r25, r26)
			K[26] = (r30 * r2)
			r30 = (0.0 - r4)
			K[12] = fma(r11, r21, r30)
			r30 = (0.0 - r21)
			K[9] = fma(r11, r4, r30)
			K[13] = fma(r11, r26, r25)
			r25 = (r5 * D[4][1])
			r26 = (r5 * D[6][1])
			r11 = (r5 * D[5][1])
			r5 = fma(r27, r20, r12)
			r20 = fma(r1, D[4][2], r25)
			r25 = fma(r1, D[6][2], r26)
			r26 = fma(r1, D[5][2], r11)
			r1 = fma(r5, D[4][3], r20)
			r20 = fma(r5, D[5][3], r26)
			K[11] = (r1 + D[4][4])
			r1 = fma(r5, D[6][3], r25)
			K[28] = (r20 + D[5][4])
			K[25] = (r1 + D[6][4])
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
			r6 = (K[15] * r5)
			r5 = (K[14] * r8)
			r8 = (K[18] * r7)
			r7 = (r6 * K[22])
			r9 = (r6 * K[20])
			r10 = fma(r5, K[21], r7)
			r7 = (r6 * K[7])
			r11 = fma(r5, K[8], r9)
			r9 = (0.0 * r6)
			r6 = fma(K[26], r8, r10)
			r10 = fma(r5, K[9], r7)
			r7 = fma(K[12], r8, r11)
			r11 = (0.0 + r6)
			r6 = fma(0.0, r5, r9)
			r5 = (0.0 + r7)
			r7 = fma(K[13], r8, r10)
			r10 = (r11 * K[24])
			r9 = (r11 * K[17])
			r12 = fma(0.0, r8, r6)
			r8 = fma(r5, K[27], r10)
			r10 = (0.0 + r7)
			r7 = (r11 * K[19])
			r11 = fma(r5, K[23], r9)
			r9 = (r12 + 1.0)
			r12 = fma(r10, K[30], r8)
			r8 = fma(r5, K[10], r7)
			r5 = fma(r10, K[29], r11)
			r11 = fma(K[11], r9, r12)
			r12 = fma(r10, K[16], r8)
			r10 = fma(K[28], r9, r5)
			r5 = (r11 * W[0][1])
			r8 = (r11 * W[1][1])
			r7 = (r11 * W[8][1])
			r6 = fma(K[25], r9, r12)
			r9 = (r11 * W[2][1])
			r12 = fma(r10, W[0][2], r5)
			r5 = fma(r10, W[1][2], r8)
			r8 = (r11 * W[3][1])
			r13 = fma(r10, W[8][2], r7)
			r7 = fma(r10, W[2][2], r9)
			r9 = fma(r6, W[0][3], r12)
			r12 = fma(r6, W[1][3], r5)
			r5 = fma(r10, W[3][2], r8)
			r8 = fma(r6, W[8][3], r13)
			r13 = fma(r6, W[2][3], r7)
			r7 = (r9 + W[0][4])
			r9 = (r12 + W[1][4])
			r12 = fma(r6, W[3][3], r5)
			r5 = (r13 + W[2][4])
			r13 = (r7 * W[7][1])
			r14 = (r8 + W[8][4])
			r8 = (r12 + W[3][4])
			r12 = (r5 + 0)
			r5 = fma(r9, W[7][2], r13)
			r13 = (r7 * W[6][1])
			r7 = fma(r12, W[7][3], r5)
			r5 = fma(r9, W[6][2], r13)
			r9 = (r11 * W[11][1])
			r13 = (r11 * W[9][1])
			r11 = fma(r8, W[7][4], r7)
			r7 = fma(r12, W[6][3], r5)
			r5 = (1.0 / r11)
			r11 = fma(r10, W[11][2], r9)
			r9 = fma(r10, W[9][2], r13)
			r10 = fma(r8, W[6][4], r7)
			r7 = fma(r6, W[11][3], r11)
			r11 = fma(r6, W[9][3], r9)
			r9 = (r10 * r5)
			r5 = (r7 + W[11][4])
			r7 = (r11 + W[9][4])
			r11 = (r9 * r5)
			r3 = r14
			r2 = r7
			r1 = r11
			r4 = r5
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

