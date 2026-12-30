-- oink.industries
-- lua source: lua/zarev/vp/za0076/cmn_impact_tp11_01__hit_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[9] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[12] = r2
			if r9 then
				r6 = rsq(r10)
				r5 = r6
			end
			r6 = r5
			if r11 then
				r5 = (r13 * D[8][1])
				K[29] = r5
			else
				K[29] = 0
			end
			if r11 then
				r5 = (r13 * D[9][1])
				K[13] = r5
			else
				K[13] = 0
			end
			if r12 then
				r5 = (r2 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[10] = r10
			if r12 then
				r10 = (r2 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r8 + r7)
			K[19] = r5
			if r11 then
				r11 = (r13 * D[10][1])
				K[9] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[12] = r11
			end
			if (not r12) then
				K[19] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[16] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[24] = r12
			else
				K[24] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[16] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[3]
			r6 = (r4 * 2.0)
			r12 = A.RandomAttr[2]
			r11 = floor(r6)
			r6 = (r9 * 2.0)
			r2 = floor(r6)
			r6 = (r12 * 2.0)
			r13 = floor(r6)
			r6 = (r11 > 0.0)
			r5 = (r6 and 1.0 or 0.0)
			r6 = (r11 < 0.0)
			r11 = (r6 and 1.0 or 0.0)
			r6 = (r2 < 0.0)
			r7 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r11)
			r11 = (r6 + r5)
			r5 = (r2 > 0.0)
			r2 = (r5 and 1.0 or 0.0)
			r5 = (r3 + 0)
			r6 = (r3 + (-0.12999999523162842))
			r8 = (0.0 - r7)
			r7 = (r8 + r2)
			r2 = (r13 < 0.0)
			r8 = (r2 and 1.0 or 0.0)
			r2 = fma(r5, 9, 0)
			r14 = (r13 > 0.0)
			r13 = (r14 and 1.0 or 0.0)
			r14 = fma(r5, 9, 0)
			r15 = fma(r6, 0.22988511102015882, 1.1699999570846558)
			r16 = fma(r5, 9, 0)
			r5 = fma(r6, 0.22988511102015882, 1.1699999570846558)
			r17 = (r4 + r12)
			r18 = (r12 + r9)
			r19 = (r3 >= 0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r8)
			r8 = (r19 + r13)
			r13 = fma(r17, 0.5, (-0.5))
			r17 = (r3 >= 0.12999999523162842)
			r19 = (r17 and 1.0 or 0.0)
			r17 = fma(r18, 0.5, (-0.5))
			r18 = fma(r20, 0, 0)
			r21 = fma(r20, 0, 0)
			r22 = fma(r20, 0, 0)
			r23 = fma(r6, 0.22988511102015882, 1.1699999570846558)
			r6 = (0.0 - r19)
			r24 = fma(r20, r6, r20)
			r20 = (r13 * 0)
			r13 = (r17 * 0)
			r17 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (r4 + r9)
			r27 = fma(r2, r24, r21)
			r21 = fma(r26, 0.5, (-0.5))
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = fma(r14, r24, r22)
			r14 = fma(r16, r24, r18)
			r16 = fma(r20, 2.0, 0)
			r20 = fma(r13, 2.0, 0)
			r13 = (r21 * 0)
			r21 = (0.0 - r3)
			r18 = fma(r19, r21, r19)
			r21 = (r7 * 0)
			r7 = A.ScaleAttr[3]
			r19 = (r8 * 0)
			r8 = (r11 * 0)
			r11 = fma(r13, 2.0, 0)
			r13 = fma(r15, r18, r27)
			r15 = fma(r5, r18, r26)
			r5 = fma(r23, r18, r14)
			r18 = A.ScaleAttr[2]
			r14 = (r16 * r19)
			r23 = (r20 * r21)
			r26 = (r11 * r8)
			r27 = (r19 * r17)
			r19 = (r21 * r6)
			r21 = (r8 * r25)
			r8 = fma(r3, 1.3700000047683716, r13)
			r13 = fma(r3, 1.3700000047683716, r15)
			r15 = fma(r3, 1.3700000047683716, r5)
			r3 = fma(r27, (-2.0), r17)
			r17 = fma(r19, (-2.0), r6)
			r6 = fma(r14, (-2.0), r16)
			r14 = fma(r23, (-2.0), r20)
			r23 = fma(r26, (-2.0), r11)
			r11 = fma(r21, (-2.0), r25)
			r25 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = (r12 + (-0.5))
			r12 = (r10 * r8)
			r8 = fma(r4, 0, r11)
			r11 = A.ScaleAttr[4]
			r4 = fma(r25, 0, r3)
			r25 = fma(r9, 0, r17)
			r9 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r10 = (r1 + D[2][4])
			r21 = fma(r23, r1, r8)
			r8 = fma(r6, r1, r4)
			r4 = (r13 * r18)
			r13 = (r15 * r7)
			r15 = fma(r14, r1, r25)
			r25 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r7 = (r10 * r10)
			r18 = cos(r21)
			r6 = sin(r21)
			r21 = cos(r8)
			r23 = (r7 * 0)
			r7 = sin(r8)
			K[20] = (r4 * D[3][3])
			r4 = cos(r15)
			r8 = sin(r15)
			K[8] = (r12 * D[3][2])
			r12 = (r23 * 0.5)
			r15 = (r12 * (-1))
			r12 = (r23 * 0.5)
			r26 = (r12 * 0)
			r12 = (r23 * 0.5)
			r23 = (r12 * 0)
			K[17] = (r13 * D[3][4])
			K[18] = (0.0 - r6)
			K[15] = (r18 * r4)
			K[14] = (r18 * r21)
			r13 = (r21 * r4)
			r12 = (r7 * r8)
			K[22] = (r18 * r8)
			r20 = (r21 * r8)
			r21 = (r7 * r4)
			r4 = fma(r10, r9, r23)
			K[28] = fma(r6, r13, r12)
			K[7] = (r18 * r7)
			r7 = fma(r10, r17, r15)
			r15 = fma(r10, r3, r26)
			r26 = (0.0 - r21)
			K[26] = fma(r6, r20, r26)
			r26 = fma(r4, r11, r25)
			r25 = (0.0 - r20)
			K[30] = fma(r6, r21, r25)
			r21 = fma(r7, r11, r14)
			K[11] = fma(r6, r12, r13)
			r6 = (r26 * D[4][1])
			r12 = fma(r15, r11, r1)
			r11 = (r26 * D[6][1])
			r1 = fma(r21, D[4][2], r6)
			r6 = (r26 * D[5][1])
			r26 = fma(r21, D[6][2], r11)
			r11 = fma(r12, D[4][3], r1)
			r1 = fma(r21, D[5][2], r6)
			K[25] = (r11 + D[4][4])
			r11 = fma(r12, D[5][3], r1)
			r1 = fma(r12, D[6][3], r26)
			K[23] = (r11 + D[5][4])
			K[21] = (r1 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[20] * r8)
			r8 = (K[8] * r6)
			r6 = (r5 * K[18])
			r9 = (K[17] * r7)
			r7 = fma(r8, K[15], r6)
			r6 = (r5 * K[14])
			r10 = fma(K[22], r9, r7)
			r7 = fma(r8, K[28], r6)
			r6 = (r5 * K[7])
			r11 = (0.0 + r10)
			r10 = (0.0 * r5)
			r5 = fma(K[26], r9, r7)
			r7 = fma(r8, K[30], r6)
			r6 = (r11 * K[29])
			r12 = fma(0.0, r8, r10)
			r8 = (0.0 + r5)
			r5 = fma(K[11], r9, r7)
			r7 = fma(0.0, r9, r12)
			r12 = fma(r8, K[10], r6)
			r6 = (0.0 + r5)
			r5 = (r11 * K[13])
			r9 = (r11 * K[9])
			r11 = (r7 + 1.0)
			r7 = fma(r6, K[27], r12)
			r12 = fma(r8, K[19], r5)
			r5 = fma(r8, K[12], r9)
			r9 = fma(K[25], r11, r7)
			r7 = fma(r6, K[24], r12)
			r12 = fma(r6, K[16], r5)
			r6 = (r9 * W[11][1])
			r5 = (r9 * W[10][1])
			r8 = (r9 * W[8][1])
			r10 = fma(K[23], r11, r7)
			r7 = (r9 * W[9][1])
			r9 = fma(K[21], r11, r12)
			r12 = fma(r10, W[11][2], r6)
			r6 = fma(r10, W[10][2], r5)
			r5 = fma(r10, W[8][2], r8)
			r8 = fma(r10, W[9][2], r7)
			r10 = fma(r9, W[11][3], r12)
			r12 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[8][3], r5)
			r5 = fma(r9, W[9][3], r8)
			r9 = (r10 + W[11][4])
			r10 = (r12 + W[10][4])
			r12 = (r6 + W[8][4])
			r6 = (r5 + W[9][4])
			r2 = r12
			r4 = r6
			r1 = r10
			r3 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

