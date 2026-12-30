-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_charge__trail_03.lua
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
			r7 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r7 > 0.0)
			r12 = (r5 > 0.0)
			r5 = r7
			if r10 then
				r7 = rsq(r2)
				r2 = r7
			else
				r2 = 0
			end
			r7 = mn(0.0, r4)
			r13 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r13 = 0
			end
			K[17] = r13
			if r12 then
				r14 = rsq(r9)
				r5 = r14
			end
			r14 = (r7 + (-0.0))
			r7 = clamp(r14, 0.0, 1.0)
			r14 = r5
			if r10 then
				r9 = (r13 * D[8][1])
				r15 = r9
			else
				r15 = 0
			end
			K[21] = r15
			if r10 then
				r15 = (r13 * D[9][1])
				K[29] = r15
			else
				K[29] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r9 = r15
			else
				r9 = 0
			end
			K[23] = r9
			if r11 then
				r9 = (r8 * D[9][2])
				r15 = r9
			else
				r15 = 0
			end
			K[8] = r15
			if r10 then
				r15 = (r13 * D[10][1])
				K[17] = r15
			end
			r15 = (r7 + r6)
			if r11 then
				r7 = (r8 * D[10][2])
				r2 = r7
			end
			K[26] = r2
			if (not r10) then
				K[21] = 0
			end
			if (not r11) then
				K[26] = 0
			end
			if (not r11) then
				K[8] = 0
			end
			if (not r11) then
				K[23] = 0
			end
			if r12 then
				r11 = (r5 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[25] = r10
			if r12 then
				r10 = (r5 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[18] = r11
			if r12 then
				r11 = (r5 * D[10][3])
				r14 = r11
			end
			K[12] = r14
			if (not r12) then
				K[12] = 0
			end
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[25] = 0
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r11 = (r4 * 2.0)
			r5 = floor(r11)
			r11 = (r12 * 2.0)
			r10 = floor(r11)
			r11 = (r14 * 2.0)
			r2 = floor(r11)
			r11 = (r5 < 0.0)
			r7 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r8 = (r5 > 0.0)
			r5 = (r8 and 1.0 or 0.0)
			r8 = (r10 < 0.0)
			r6 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.37000000476837158))
			r13 = (r10 > 0.0)
			r10 = (r13 and 1.0 or 0.0)
			r13 = fma((-0.40540533574329413), r11, 1)
			r9 = (0.0 - r7)
			r7 = (r9 + r5)
			r5 = fma((-0.27027033122461769), r11, 1)
			r9 = (r2 < 0.0)
			r16 = (r9 and 1.0 or 0.0)
			r9 = (r2 > 0.0)
			r2 = (r9 and 1.0 or 0.0)
			r9 = fma((-0.27027033122461769), r11, 1)
			r11 = (r4 + r12)
			r17 = (r12 + r14)
			r18 = (r4 + r14)
			r19 = fma(r8, (-0.95238090282304633), 0.89999997615814209)
			r20 = fma(r8, (-1.3492063972625006), 0.85000002384185791)
			r21 = (0.0 - r6)
			r6 = (r21 + r10)
			r10 = fma(r11, 0.5, (-0.5))
			r11 = fma(r17, 0.5, (-0.5))
			r17 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = fma(r8, (-0.95238090282304633), 0.89999997615814209)
			r8 = (0.0 - r16)
			r16 = (r8 + r2)
			r2 = (r3 >= 0)
			r8 = (r2 and 1.0 or 0.0)
			r2 = fma(r18, 0.5, (-0.5))
			r18 = (r3 >= 0.37000000476837158)
			r24 = (r18 and 1.0 or 0.0)
			r18 = (r11 * 0)
			r11 = fma(r8, (-1), 1)
			r25 = (r10 * 0)
			r10 = (0.0 - r24)
			r26 = fma(r8, r10, r8)
			r10 = (r2 * 0)
			r2 = (r6 * 0)
			r6 = fma(r25, 2.0, 0)
			r25 = fma(r9, r26, r11)
			r9 = (r7 * 0)
			r7 = fma(r10, 2.0, 0)
			r10 = fma(r8, (-1), 1)
			r11 = fma(r8, (-1), 1)
			r8 = fma(r18, 2.0, 0)
			r18 = (r6 * r2)
			r27 = (r16 * 0)
			r16 = (r2 * r17)
			r2 = (r9 * r22)
			r28 = (r7 * r9)
			r9 = (r3 >= 1)
			r3 = (r9 and 1.0 or 0.0)
			r9 = fma(r18, (-2.0), r6)
			r18 = (r27 * r21)
			r6 = fma(r16, (-2.0), r17)
			r16 = fma(r2, (-2.0), r22)
			r2 = fma(r28, (-2.0), r7)
			r28 = A.ScaleAttr[2]
			r7 = (r4 + (-0.5))
			r4 = (r14 + (-0.5))
			r14 = (r8 * r27)
			r27 = fma(r5, r26, r11)
			r11 = fma(r18, (-2.0), r21)
			r21 = (r12 + (-0.5))
			r12 = fma(r7, 6.2831854820251465, r6)
			r6 = fma(r4, 6.2831854820251465, r16)
			r4 = fma(r13, r26, r10)
			r10 = (0.0 - r3)
			r13 = fma(r24, r10, r24)
			r24 = fma(r14, (-2.0), r8)
			r14 = A.ScaleAttr[3]
			r8 = fma(r21, 6.2831854820251465, r11)
			r21 = fma(r9, r1, r12)
			r12 = fma(r2, r1, r6)
			r6 = fma(r20, r13, r4)
			r20 = fma(r19, r13, r25)
			r25 = fma(r23, r13, r27)
			r27 = fma(r24, r1, r8)
			r8 = cos(r21)
			r24 = fma(r3, 0, r6)
			r6 = sin(r21)
			r21 = fma(r3, 0.30000001192092896, r20)
			r20 = cos(r12)
			r1 = fma(r3, 0.30000001192092896, r25)
			r3 = sin(r12)
			r12 = cos(r27)
			r25 = (r24 * r28)
			r24 = sin(r27)
			r27 = (r15 * r21)
			K[9] = (r25 * D[3][3])
			r25 = (r1 * r14)
			r1 = (r6 * r20)
			r14 = (r8 * r3)
			K[27] = (r27 * D[3][2])
			r27 = (r3 * r6)
			r21 = (r8 * r20)
			K[13] = (r25 * D[3][4])
			r25 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r23 = (0.0 - r14)
			K[24] = fma(r24, r1, r23)
			K[22] = (r12 * r20)
			K[28] = (r12 * r6)
			K[20] = fma(r24, r27, r21)
			K[19] = fma(r24, r21, r27)
			K[7] = (r12 * r3)
			r3 = (0.0 - r1)
			K[30] = fma(r24, r14, r3)
			K[11] = (r12 * r8)
			K[10] = (0.0 - r24)
			r24 = (r25 * D[4][1])
			r8 = (r25 * D[6][1])
			r12 = (r25 * D[5][1])
			r25 = fma(r15, D[4][2], r24)
			r24 = fma(r15, D[6][2], r8)
			r8 = fma(r15, D[5][2], r12)
			r15 = fma(r28, D[4][3], r25)
			r25 = fma(r28, D[6][3], r24)
			r24 = fma(r28, D[5][3], r8)
			K[16] = (r15 + D[4][4])
			K[14] = (r25 + D[6][4])
			K[15] = (r24 + D[5][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[9] * r8)
			r8 = (K[27] * r6)
			r6 = (r5 * K[24])
			r9 = (K[13] * r7)
			r7 = (r5 * K[20])
			r10 = (r5 * K[28])
			r11 = fma(r8, K[22], r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[7], r7)
			r7 = fma(r8, K[10], r10)
			r10 = fma(K[19], r9, r11)
			r11 = fma(0.0, r8, r6)
			r6 = fma(K[30], r9, r5)
			r5 = (0.0 + r10)
			r10 = fma(K[11], r9, r7)
			r7 = fma(0.0, r9, r11)
			r11 = (0.0 + r6)
			r6 = (r5 * K[21])
			r9 = (r7 + 1.0)
			r7 = fma(r11, K[23], r6)
			r6 = (r5 * K[29])
			r8 = (0.0 + r10)
			r10 = (r5 * K[17])
			r5 = fma(r11, K[8], r6)
			r6 = fma(r8, K[25], r7)
			r7 = fma(r11, K[26], r10)
			r11 = fma(r8, K[18], r5)
			r5 = fma(K[16], r9, r6)
			r6 = fma(r8, K[12], r7)
			r8 = fma(K[15], r9, r11)
			r11 = (r5 * W[0][1])
			r7 = fma(K[14], r9, r6)
			r9 = (r5 * W[1][1])
			r6 = (r5 * W[2][1])
			r10 = (r5 * W[9][1])
			r12 = (r5 * W[8][1])
			r13 = fma(r8, W[0][2], r11)
			r11 = fma(r8, W[1][2], r9)
			r9 = fma(r8, W[2][2], r6)
			r6 = (r5 * W[3][1])
			r14 = fma(r8, W[9][2], r10)
			r10 = fma(r7, W[0][3], r13)
			r13 = fma(r7, W[1][3], r11)
			r11 = fma(r7, W[2][3], r9)
			r9 = fma(r8, W[3][2], r6)
			r6 = fma(r7, W[9][3], r14)
			r14 = (r10 + W[0][4])
			r10 = (r13 + W[1][4])
			r13 = (r11 + W[2][4])
			r11 = fma(r7, W[3][3], r9)
			r9 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r13 + (-0.10000000149011612))
			r13 = (r11 + W[3][4])
			r11 = fma(r10, W[7][2], r9)
			r9 = fma(r10, W[6][2], r15)
			r15 = (r5 * W[11][1])
			r5 = fma(r14, W[7][3], r11)
			r11 = fma(r14, W[6][3], r9)
			r9 = fma(r8, W[11][2], r15)
			r15 = fma(r8, W[8][2], r12)
			r12 = fma(r13, W[7][4], r5)
			r5 = fma(r13, W[6][4], r11)
			r13 = (1.0 / r12)
			r12 = fma(r7, W[11][3], r9)
			r9 = fma(r7, W[8][3], r15)
			r7 = (r12 + W[11][4])
			r12 = (r9 + W[8][4])
			r9 = (r5 * r13)
			r13 = (r6 + W[9][4])
			r6 = (r9 * r7)
			r4 = r12
			r3 = r13
			r1 = r6
			r2 = r7
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

