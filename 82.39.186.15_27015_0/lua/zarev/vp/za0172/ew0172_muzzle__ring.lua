-- oink.industries
-- lua source: lua/zarev/vp/za0172/ew0172_muzzle__ring.lua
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = A.RandomAttr[1]
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r8)
			r10 = (r7 > 0.0)
			r7 = sqrt(r9)
			r11 = (r5 > 0.0)
			r5 = mn(0.0, r6)
			r12 = D[10][3]
			if r10 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = (r7 > 0.0)
			r7 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r7 = 0
			end
			K[17] = r7
			r8 = (r5 + (-0.0))
			r5 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r2 = 0
			end
			K[23] = r2
			if r13 then
				r8 = rsq(r9)
				r12 = r8
			end
			r8 = r12
			if r10 then
				r12 = (r7 * D[8][1])
				K[22] = r12
			else
				K[22] = 0
			end
			if r10 then
				r12 = (r7 * D[9][1])
				K[29] = r12
			else
				K[29] = 0
			end
			if r11 then
				r12 = (r2 * D[8][2])
				r9 = r12
			else
				r9 = 0
			end
			K[8] = r9
			if r11 then
				r9 = (r2 * D[9][2])
				r12 = r9
			else
				r12 = 0
			end
			r9 = (r5 + r4)
			K[18] = r12
			if r10 then
				r10 = (r7 * D[10][1])
				K[17] = r10
			end
			if r11 then
				r10 = (r2 * D[10][2])
				K[23] = r10
			end
			if (not r11) then
				K[18] = 0
			end
			if (not r11) then
				K[8] = 0
			end
			if (not r13) then
				r8 = 0
			end
			K[15] = r8
			if r13 then
				r11 = (r8 * D[8][3])
				K[24] = r11
			else
				K[24] = 0
			end
			if r13 then
				r11 = (r8 * D[9][3])
				K[7] = r11
			else
				K[7] = 0
			end
			if r13 then
				r13 = (r8 * D[10][3])
				K[15] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r11 = (r6 * 2.0)
			r10 = floor(r11)
			r11 = (r13 * 2.0)
			r2 = floor(r11)
			r11 = (r6 + r13)
			r7 = (r13 + r8)
			r12 = (r6 + r8)
			r4 = (r8 * 2.0)
			r5 = floor(r4)
			r4 = fma(r11, 0.5, (-0.5))
			r11 = fma(r7, 0.5, (-0.5))
			r7 = fma(r12, 0.5, (-0.5))
			r12 = (r10 < 0.0)
			r14 = (r12 and 1.0 or 0.0)
			r12 = (r10 > 0.0)
			r10 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r15 = (r2 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r2 > 0.0)
			r2 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.31000000238418579))
			r17 = (r5 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r5 > 0.0)
			r5 = (r17 and 1.0 or 0.0)
			r17 = (r4 * 0)
			r4 = (r11 * 0)
			r11 = (r7 * 0.034906584769487381)
			r7 = (0.0 - r14)
			r14 = (r7 + r10)
			r10 = fma(r12, 0.41935482010260844, 1)
			r7 = fma(r12, 0.41935482010260844, 1)
			r19 = (0.0 - r16)
			r16 = (r19 + r2)
			r19 = fma(r12, 0.41935482010260844, 1)
			r12 = (0.0 - r18)
			r18 = (r12 + r5)
			r12 = fma(r15, 0.10144935173037899, 1.1299999952316284)
			r5 = fma(r15, 0.10144935173037899, 1.1299999952316284)
			r2 = fma(r15, 0.10144935173037899, 1.1299999952316284)
			r15 = fma(r17, 2.0, 0)
			r17 = fma(r4, 2.0, 0)
			r4 = fma(r11, 2.0, 0.34906584024429321)
			r11 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = (r3 >= 0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r3 >= 0.31000000238418579)
			r24 = (r22 and 1.0 or 0.0)
			r22 = (r1 * (-0.029146317580716615))
			r25 = fma(r23, (-1), 1)
			r26 = fma(r23, (-1), 1)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = fma(r23, (-1), 1)
			r28 = (0.0 - r24)
			r29 = fma(r23, r28, r23)
			r28 = (r16 * 0)
			r16 = (r18 * 0)
			r18 = exp2(r22)
			r22 = (r14 * 0)
			r14 = fma(r10, r29, r25)
			r25 = (0.0 - r3)
			r10 = fma(r24, r25, r24)
			r24 = fma(r19, r29, r27)
			r19 = fma(r7, r29, r26)
			r29 = (r22 * r21)
			r26 = (r16 * r20)
			r7 = (r28 * r11)
			r27 = fma(r12, r10, r14)
			r14 = (r17 * r16)
			r16 = fma(r5, r10, r19)
			r19 = A.ScaleAttr[2]
			r5 = fma(r29, (-2.0), r21)
			r21 = fma(r26, (-2.0), r20)
			r26 = (r4 * r22)
			r22 = (r8 + (-0.5))
			r8 = (r13 + (-0.5))
			r13 = fma(r7, (-2.0), r11)
			r7 = A.ScaleAttr[3]
			r11 = fma(r18, (-50.000047683761295), 50.000047683761295)
			r18 = (r15 * r28)
			r28 = (r6 + (-0.5))
			r6 = fma(r14, (-2.0), r17)
			r17 = fma(r26, (-2.0), r4)
			r26 = fma(r22, 6.2831854820251465, r5)
			r22 = fma(r8, 0, r21)
			r8 = fma(r18, (-2.0), r15)
			r18 = fma(r28, 0, r13)
			r28 = fma(r3, 1.2000000476837158, r27)
			r27 = fma(r17, r11, r26)
			r26 = fma(r6, r11, r22)
			r22 = A.ScaleAttr[4]
			r6 = fma(r2, r10, r24)
			r2 = fma(r8, r11, r18)
			r11 = (r9 * r28)
			r28 = (r1 + D[2][4])
			r1 = fma(r3, 1.2000000476837158, r16)
			r16 = sin(r27)
			r9 = cos(r27)
			r27 = fma(r3, 1.2000000476837158, r6)
			r6 = sin(r26)
			r3 = cos(r26)
			K[25] = (r11 * D[3][2])
			K[16] = sin(r2)
			r11 = (r27 * r7)
			r7 = A.LocalVecAttr[1]
			r27 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r18 = (r1 * r19)
			r19 = cos(r2)
			r2 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			K[21] = (r11 * D[3][4])
			r11 = (r9 * r6)
			r24 = (r28 * r28)
			r10 = (r16 * r3)
			r17 = (r3 * r9)
			r13 = (r16 * r6)
			K[27] = (r18 * D[3][3])
			r18 = (r24 * 0)
			r24 = (0.0 - r10)
			K[11] = fma(K[16], r11, r24)
			K[9] = (r19 * r9)
			K[10] = fma(K[16], r13, r17)
			r9 = (r18 * 0.5)
			r24 = (r9 * 0)
			r9 = (r18 * 0.5)
			r15 = (r9 * 1)
			r9 = (r18 * 0.5)
			r18 = (r9 * 0)
			K[19] = (r19 * r16)
			r16 = (r19 * r6)
			r6 = fma(r28, r7, r18)
			K[30] = fma(K[16], r17, r13)
			r17 = fma(r28, r26, r15)
			r15 = fma(r28, r27, r24)
			K[26] = (0.0 - r16)
			r16 = fma(r6, r22, r2)
			r6 = (0.0 - r11)
			K[28] = fma(K[16], r10, r6)
			r6 = fma(r15, r22, r1)
			r15 = (r19 * r3)
			r19 = (r16 * D[4][1])
			r3 = fma(r17, r22, r8)
			r22 = (r16 * D[6][1])
			K[12] = (0.0 - r15)
			r15 = fma(r6, D[4][2], r19)
			r19 = (r16 * D[5][1])
			r16 = fma(r3, D[4][3], r15)
			r15 = fma(r6, D[5][2], r19)
			r19 = fma(r6, D[6][2], r22)
			K[20] = (r16 + D[4][4])
			r16 = fma(r3, D[5][3], r15)
			r15 = fma(r3, D[6][3], r19)
			K[14] = (r16 + D[5][4])
			K[13] = (r15 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[25] * r8)
			r8 = (K[21] * r7)
			r7 = (K[11] * r8)
			r9 = fma(r6, K[10], r7)
			r7 = (K[9] * r8)
			r10 = (K[27] * r5)
			r5 = fma(K[19], r6, r7)
			r7 = fma(r10, K[26], r9)
			r9 = (K[30] * r8)
			r11 = fma(K[16], r10, r5)
			r5 = (0.0 * r8)
			r8 = (0.0 + r7)
			r7 = fma(K[28], r6, r9)
			r9 = (0.0 + r11)
			r11 = fma(0.0, r6, r5)
			r6 = (r8 * K[22])
			r5 = fma(r10, K[12], r7)
			r7 = (0.0 - r10)
			r10 = fma(0.0, r7, r11)
			r7 = fma(r9, K[8], r6)
			r6 = (r8 * K[29])
			r11 = (0.0 + r5)
			r5 = (r8 * K[17])
			r8 = (r10 + 1.0)
			r10 = fma(r11, K[24], r7)
			r7 = fma(r9, K[18], r6)
			r6 = fma(r9, K[23], r5)
			r5 = fma(K[20], r8, r10)
			r10 = fma(r11, K[7], r7)
			r7 = fma(r11, K[15], r6)
			r11 = (r5 * W[11][1])
			r6 = (r5 * W[10][1])
			r9 = (r5 * W[9][1])
			r12 = fma(K[14], r8, r10)
			r10 = (r5 * W[8][1])
			r5 = fma(K[13], r8, r7)
			r7 = fma(r12, W[11][2], r11)
			r11 = fma(r12, W[10][2], r6)
			r6 = fma(r12, W[9][2], r9)
			r9 = fma(r12, W[8][2], r10)
			r12 = fma(r5, W[11][3], r7)
			r7 = fma(r5, W[10][3], r11)
			r11 = fma(r5, W[9][3], r6)
			r6 = fma(r5, W[8][3], r9)
			r5 = (r12 + W[11][4])
			r12 = (r7 + W[10][4])
			r7 = (r11 + W[9][4])
			r11 = (r6 + W[8][4])
			r2 = r11
			r3 = r7
			r1 = r12
			r4 = r5
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

