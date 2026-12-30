-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_charge__trail_charge.lua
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
			r10 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			r9 = mn(0.0, r6)
			if r11 then
				r12 = rsq(r4)
				r4 = r12
			else
				r4 = 0
			end
			r12 = r4
			if (not r11) then
				r12 = 0
			end
			K[27] = r12
			if r2 then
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
			if (not r2) then
				r4 = 0
			end
			K[25] = r4
			if (not r8) then
				r5 = 0
			end
			K[16] = r5
			r7 = (r9 + r10)
			if r11 then
				r9 = (r12 * D[8][1])
				K[29] = r9
			else
				K[29] = 0
			end
			if r11 then
				r9 = (r12 * D[9][1])
				K[8] = r9
			else
				K[8] = 0
			end
			if r2 then
				r9 = (r4 * D[8][2])
				K[23] = r9
			else
				K[23] = 0
			end
			if r2 then
				r9 = (r4 * D[9][2])
				K[7] = r9
			else
				K[7] = 0
			end
			if r8 then
				r9 = (r5 * D[8][3])
				r10 = r9
			else
				r10 = 0
			end
			K[26] = r10
			if r8 then
				r10 = (r5 * D[9][3])
				K[13] = r10
			else
				K[13] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[27] = r11
			end
			if r2 then
				r2 = (r4 * D[10][2])
				K[25] = r2
			end
			if r8 then
				r2 = (r5 * D[10][3])
				K[16] = r2
			end
			if (not r8) then
				K[26] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = (r6 * 2.0)
			r2 = floor(r8)
			r8 = A.RandomAttr[2]
			r5 = A.RandomAttr[3]
			r4 = (r2 < 0.0)
			r11 = (r4 and 1.0 or 0.0)
			r4 = (r2 > 0.0)
			r2 = (r4 and 1.0 or 0.0)
			r4 = (r8 * 2.0)
			r12 = (0.0 - r11)
			r11 = (r12 + r2)
			r2 = floor(r4)
			r4 = (r3 >= 0)
			r12 = (r4 and 1.0 or 0.0)
			r4 = (r5 * 2.0)
			r10 = (r6 + r5)
			r9 = floor(r4)
			r4 = (r3 + 0)
			r13 = (r3 + (-0.37000000476837158))
			r14 = (r2 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (r2 > 0.0)
			r2 = (r14 and 1.0 or 0.0)
			r14 = fma((-0.40540533574329413), r4, 1)
			r16 = fma((-0.27991887324669718), r4, 1)
			r17 = (r9 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(r13, (-0.17460319863125029), 0.93999999761581421)
			r19 = (r9 > 0.0)
			r9 = (r19 and 1.0 or 0.0)
			r19 = fma((-0.16216216651604412), r4, 1)
			r4 = (r6 + r8)
			r20 = (r8 + r5)
			r21 = fma(r10, 0.5, (-0.5))
			r10 = (0.0 - r15)
			r15 = (r10 + r2)
			r10 = (0.0 - r18)
			r18 = (r10 + r9)
			r9 = fma(r12, (-1), 1)
			r10 = fma(r4, 0.5, (-0.5))
			r4 = fma(r20, 0.5, (-0.5))
			r20 = A.InitRotateAttr[1]
			r2 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = fma(r12, (-1), 1)
			r24 = (r21 * 0)
			r21 = fma(r13, (-0.31746039555156341), 0.85000002384185791)
			r25 = fma(r13, (-0.1054444964381967), 0.89643001556396484)
			r13 = (r10 * 0)
			r10 = (r3 >= 0.37000000476837158)
			r26 = (r10 and 1.0 or 0.0)
			r10 = (r4 * 0)
			r4 = fma(r24, 2.0, 0)
			r24 = fma(r12, (-1), 1)
			r27 = (r18 * 0)
			r18 = A.ScaleAttr[2]
			r28 = (0.0 - r26)
			r29 = fma(r12, r28, r12)
			r28 = fma(r13, 2.0, 0)
			r13 = (r15 * 0)
			r15 = (r11 * 0)
			r11 = fma(r10, 2.0, 0)
			r10 = fma(r19, r29, r24)
			r24 = (r28 * r13)
			r19 = (r4 * r15)
			r12 = (r13 * r20)
			r13 = (r15 * r22)
			r15 = fma(r14, r29, r9)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = fma(r24, (-2.0), r28)
			r28 = (r27 * r2)
			r24 = fma(r12, (-2.0), r20)
			r12 = fma(r13, (-2.0), r22)
			r22 = (r6 + (-0.5))
			r6 = (r5 + (-0.5))
			r5 = fma(r16, r29, r23)
			r23 = fma(r19, (-2.0), r4)
			r4 = fma(r28, (-2.0), r2)
			r2 = (r11 * r27)
			r27 = (r8 + (-0.5))
			r8 = fma(r22, 6.2831854820251465, r24)
			r22 = fma(r6, 6.2831854820251465, r12)
			r6 = (0.0 - r3)
			r12 = fma(r26, r6, r26)
			r6 = fma(r2, (-2.0), r11)
			r2 = fma(r27, 6.2831854820251465, r4)
			r27 = A.ScaleAttr[3]
			r4 = fma(r14, r1, r8)
			r14 = fma(r23, r1, r22)
			r23 = fma(r21, r12, r15)
			r15 = fma(r17, r12, r10)
			r10 = fma(r25, r12, r5)
			r5 = fma(r6, r1, r2)
			r2 = fma(r3, 0.64999997615814209, r23)
			r23 = sin(r4)
			r6 = cos(r4)
			r4 = fma(r3, 0.82999998331069946, r15)
			r15 = cos(r14)
			r1 = sin(r14)
			r14 = fma(r3, 0.82999998331069946, r10)
			r3 = (r2 * r18)
			K[14] = sin(r5)
			r2 = (r7 * r4)
			r4 = cos(r5)
			K[11] = (r3 * D[3][3])
			r3 = (r14 * r27)
			K[18] = (r2 * D[3][2])
			r2 = (r23 * r15)
			r27 = (r1 * r6)
			r14 = (r23 * r1)
			r5 = (r6 * r15)
			r7 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			K[24] = (r3 * D[3][4])
			r3 = (0.0 - r27)
			K[22] = fma(K[14], r2, r3)
			K[21] = (r15 * r4)
			K[20] = (r1 * r4)
			K[19] = fma(K[14], r14, r5)
			K[9] = fma(K[14], r5, r14)
			r14 = (0.0 - r2)
			K[30] = fma(K[14], r27, r14)
			K[28] = (r23 * r4)
			K[12] = (r6 * r4)
			r4 = (r7 * D[4][1])
			r6 = (r7 * D[6][1])
			r23 = (r7 * D[5][1])
			r7 = fma(r18, D[4][2], r4)
			r4 = fma(r18, D[6][2], r6)
			r6 = fma(r18, D[5][2], r23)
			r23 = fma(r10, D[4][3], r7)
			r7 = fma(r10, D[5][3], r6)
			K[17] = (r23 + D[4][4])
			K[15] = (r7 + D[5][4])
			r7 = fma(r10, D[6][3], r4)
			K[10] = (r7 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[11] * r8)
			r8 = (K[18] * r6)
			r6 = (K[24] * r7)
			r7 = (r5 * K[22])
			r9 = (r5 * K[19])
			r10 = fma(r8, K[21], r7)
			r7 = fma(r8, K[20], r9)
			r9 = (r5 * K[28])
			r11 = (0.0 * r5)
			r5 = fma(K[9], r6, r10)
			r10 = fma(K[30], r6, r7)
			r7 = (0.0 - r8)
			r12 = fma(K[14], r7, r9)
			r9 = (0.0 + r5)
			r5 = (0.0 + r10)
			r10 = fma(0.0, r8, r11)
			r8 = (r9 * K[29])
			r11 = fma(K[12], r6, r12)
			r12 = fma(0.0, r6, r10)
			r10 = fma(r5, K[23], r8)
			r8 = (r9 * K[8])
			r6 = (0.0 + r11)
			r11 = (r9 * K[27])
			r9 = (r12 + 1.0)
			r12 = fma(r5, K[7], r8)
			r8 = fma(r6, K[26], r10)
			r10 = fma(r5, K[25], r11)
			r11 = fma(r6, K[13], r12)
			r12 = fma(K[17], r9, r8)
			r8 = fma(r6, K[16], r10)
			r10 = fma(K[15], r9, r11)
			r11 = (r12 * W[11][1])
			r6 = (r12 * W[10][1])
			r5 = (r12 * W[9][1])
			r7 = (r12 * W[8][1])
			r12 = fma(K[10], r9, r8)
			r9 = fma(r10, W[11][2], r11)
			r11 = fma(r10, W[10][2], r6)
			r6 = fma(r10, W[9][2], r5)
			r5 = fma(r10, W[8][2], r7)
			r7 = fma(r12, W[11][3], r9)
			r9 = fma(r12, W[10][3], r11)
			r11 = fma(r12, W[9][3], r6)
			r6 = fma(r12, W[8][3], r5)
			r12 = (r7 + W[11][4])
			r7 = (r9 + W[10][4])
			r9 = (r11 + W[9][4])
			r11 = (r6 + W[8][4])
			r3 = r11
			r4 = r9
			r1 = r7
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

