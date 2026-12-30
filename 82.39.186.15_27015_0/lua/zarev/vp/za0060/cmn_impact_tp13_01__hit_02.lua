-- oink.industries
-- lua source: lua/zarev/vp/za0060/cmn_impact_tp13_01__hit_02.lua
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
			K[8] = r13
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
			K[10] = r2
			if r9 then
				r6 = rsq(r10)
				r5 = r6
			end
			r6 = r5
			if r11 then
				r5 = (r13 * D[8][1])
				K[22] = r5
			else
				K[22] = 0
			end
			if r11 then
				r5 = (r13 * D[9][1])
				K[11] = r5
			else
				K[11] = 0
			end
			if r12 then
				r5 = (r2 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[9] = r10
			if r12 then
				r10 = (r2 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r8 + r7)
			K[29] = r5
			if r11 then
				r11 = (r13 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[10] = r11
			end
			if (not r12) then
				K[29] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[15] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[25] = r12
			else
				K[25] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[15] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r9 * 2.0)
			r2 = floor(r12)
			r12 = (r6 * 2.0)
			r13 = floor(r12)
			r12 = (r11 < 0.0)
			r5 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.12999999523162842))
			r7 = (r11 > 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = (r3 + 0)
			r8 = (r2 < 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r5)
			r5 = (r8 + r11)
			r11 = fma(r7, 8.2307699361496685, 0)
			r8 = (r2 > 0.0)
			r2 = (r8 and 1.0 or 0.0)
			r8 = fma(r7, 8.2307699361496685, 0)
			r15 = fma(r7, 8.2307699361496685, 0)
			r7 = fma(0.34482752950806711, r12, 1.0700000524520874)
			r16 = fma(0.34482752950806711, r12, 1.0700000524520874)
			r17 = (r4 + r9)
			r18 = (r9 + r6)
			r19 = (r4 + r6)
			r20 = fma(0.34482752950806711, r12, 1.0700000524520874)
			r12 = (r13 < 0.0)
			r21 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r14)
			r14 = (r12 + r2)
			r12 = (r13 > 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = fma(r17, 0.5, (-0.5))
			r17 = fma(r18, 0.5, (-0.5))
			r18 = fma(r19, 0.5, (-0.5))
			r19 = (r3 >= 0)
			r2 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r21)
			r21 = (r19 + r13)
			r13 = (r3 >= 0.12999999523162842)
			r19 = (r13 and 1.0 or 0.0)
			r13 = (r12 * 0)
			r12 = (r17 * 0)
			r17 = (r18 * 0)
			r18 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r24 = fma(r2, 0, 0)
			r25 = fma(r2, 0, 0)
			r26 = fma(r2, 0, 0)
			r27 = (0.0 - r19)
			r28 = fma(r2, r27, r2)
			r2 = (r3 >= 1)
			r3 = (r2 and 1.0 or 0.0)
			r2 = (r14 * 0)
			r14 = A.ScaleAttr[2]
			r27 = (r21 * 0)
			r21 = fma(r8, r28, r25)
			r8 = fma(r11, r28, r24)
			r11 = (0.0 - r3)
			r24 = fma(r19, r11, r19)
			r19 = A.ScaleAttr[3]
			r11 = fma(r15, r28, r26)
			r28 = fma(r13, 2.0, 0)
			r13 = fma(r12, 2.0, 0)
			r12 = fma(r17, 2.0, 0)
			r17 = (r5 * 0)
			r5 = fma(r7, r24, r8)
			r8 = fma(r16, r24, r21)
			r16 = fma(r20, r24, r11)
			r24 = (r28 * r2)
			r20 = fma(r3, 1.3700000047683716, r5)
			r5 = (r13 * r27)
			r11 = (r12 * r17)
			r21 = fma(r3, 1.3700000047683716, r8)
			r8 = fma(r3, 1.3700000047683716, r16)
			r16 = (r2 * r18)
			r2 = (r17 * r23)
			r17 = (r27 * r22)
			r27 = fma(r24, (-2.0), r28)
			r24 = fma(r5, (-2.0), r13)
			r13 = fma(r16, (-2.0), r18)
			r16 = fma(r2, (-2.0), r23)
			r23 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = fma(r17, (-2.0), r22)
			r17 = (r9 + (-0.5))
			r9 = (r10 * r20)
			r10 = fma(r11, (-2.0), r12)
			r11 = fma(r4, 0, r16)
			r4 = A.ScaleAttr[4]
			r16 = fma(r23, 0, r13)
			r23 = fma(r17, 0, r6)
			r6 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r13 = A.LocalVecAttr[3]
			r12 = (r1 + D[2][4])
			r20 = (r21 * r14)
			r14 = fma(r10, r1, r11)
			r11 = fma(r27, r1, r16)
			r16 = (r8 * r19)
			r19 = fma(r24, r1, r23)
			r23 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			r8 = (r12 * r12)
			K[26] = (r20 * D[3][3])
			r20 = sin(r14)
			r27 = (r8 * 0)
			r8 = cos(r14)
			r14 = cos(r11)
			K[19] = (r9 * D[3][2])
			r9 = sin(r11)
			r11 = cos(r19)
			r10 = (r27 * 0.5)
			r21 = (r10 * (-1))
			r10 = sin(r19)
			r19 = (r27 * 0.5)
			r22 = (r19 * 0)
			r19 = (r27 * 0.5)
			r27 = (r19 * 0)
			K[16] = (r16 * D[3][4])
			K[17] = (0.0 - r20)
			K[14] = (r8 * r11)
			K[13] = (r8 * r14)
			r16 = (r14 * r11)
			r19 = (r9 * r10)
			r2 = fma(r12, r6, r27)
			r6 = (r14 * r10)
			r14 = (r9 * r11)
			K[18] = fma(r20, r16, r19)
			K[21] = (r8 * r10)
			K[20] = (r8 * r9)
			r8 = fma(r12, r17, r21)
			r21 = fma(r12, r13, r22)
			r22 = (0.0 - r14)
			K[30] = fma(r20, r6, r22)
			r22 = (0.0 - r6)
			K[28] = fma(r20, r14, r22)
			r22 = fma(r2, r4, r23)
			K[12] = fma(r20, r19, r16)
			r16 = fma(r8, r4, r1)
			r8 = (r22 * D[4][1])
			r1 = (r22 * D[6][1])
			r19 = fma(r21, r4, r24)
			r4 = (r22 * D[5][1])
			r22 = fma(r16, D[4][2], r8)
			r8 = fma(r16, D[6][2], r1)
			r1 = fma(r16, D[5][2], r4)
			r4 = fma(r19, D[4][3], r22)
			r22 = fma(r19, D[5][3], r1)
			K[27] = (r4 + D[4][4])
			r4 = fma(r19, D[6][3], r8)
			K[24] = (r22 + D[5][4])
			K[23] = (r4 + D[6][4])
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[26] * r8)
			r8 = (K[19] * r6)
			r6 = (r5 * K[17])
			r9 = fma(r8, K[14], r6)
			r6 = (r5 * K[13])
			r10 = (K[16] * r7)
			r7 = fma(r8, K[18], r6)
			r6 = (r5 * K[20])
			r11 = fma(K[21], r10, r9)
			r9 = fma(K[30], r10, r7)
			r7 = fma(r8, K[28], r6)
			r6 = (0.0 + r11)
			r11 = (0.0 * r5)
			r5 = (0.0 + r9)
			r9 = (r6 * K[22])
			r12 = fma(0.0, r8, r11)
			r8 = fma(K[12], r10, r7)
			r7 = fma(r5, K[9], r9)
			r9 = (r6 * K[11])
			r11 = (0.0 + r8)
			r8 = fma(0.0, r10, r12)
			r12 = (r6 * K[8])
			r6 = fma(r5, K[29], r9)
			r9 = fma(r11, K[25], r7)
			r7 = (r8 + 1.0)
			r8 = fma(r5, K[10], r12)
			r12 = fma(r11, K[7], r6)
			r6 = fma(K[27], r7, r9)
			r9 = fma(r11, K[15], r8)
			r8 = fma(K[24], r7, r12)
			r12 = (r6 * W[11][1])
			r11 = (r6 * W[10][1])
			r5 = (r6 * W[9][1])
			r10 = (r6 * W[8][1])
			r6 = fma(K[23], r7, r9)
			r7 = fma(r8, W[11][2], r12)
			r12 = fma(r8, W[10][2], r11)
			r11 = fma(r8, W[9][2], r5)
			r5 = fma(r8, W[8][2], r10)
			r10 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[10][3], r12)
			r12 = fma(r6, W[9][3], r11)
			r11 = fma(r6, W[8][3], r5)
			r5 = (r10 + W[11][4])
			r10 = (r7 + W[10][4])
			r7 = (r12 + W[9][4])
			r12 = (r11 + W[8][4])
			r4 = r12
			r3 = r7
			r1 = r10
			r2 = r5
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

