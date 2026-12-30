-- oink.industries
-- lua source: lua/zarev/vp/za0172/ew0172_bullet__ring.lua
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
			K[11] = r2
			if r9 then
				r6 = rsq(r10)
				r5 = r6
			end
			r6 = r5
			if r11 then
				r5 = (r13 * D[8][1])
				K[23] = r5
			else
				K[23] = 0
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
			K[9] = r10
			if r12 then
				r10 = (r2 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r8 + r7)
			K[20] = r5
			if r11 then
				r11 = (r13 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[11] = r11
			end
			if (not r12) then
				K[20] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[24] = r6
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
				K[24] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r4 + r9)
			r2 = (r9 + r6)
			r13 = (r4 + r6)
			r5 = fma(r12, 0.5, (-0.5))
			r12 = fma(r2, 0.5, (-0.5))
			r2 = fma(r13, 0.5, (-0.5))
			r13 = (r6 * 2.0)
			r7 = floor(r13)
			r13 = (r9 * 2.0)
			r8 = floor(r13)
			r13 = (r11 < 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r11 > 0.0)
			r11 = (r13 and 1.0 or 0.0)
			r13 = (r3 + 0)
			r15 = (r3 + (-0.31000000238418579))
			r16 = (0.0 - r14)
			r14 = (r16 + r11)
			r11 = (r3 >= 0)
			r16 = (r11 and 1.0 or 0.0)
			r11 = fma(r13, 0.41935482010260844, 1)
			r17 = fma(r13, 0.41935482010260844, 1)
			r18 = fma(r13, 0.41935482010260844, 1)
			r13 = (r7 < 0.0)
			r19 = (r13 and 1.0 or 0.0)
			r13 = (r8 < 0.0)
			r20 = (r13 and 1.0 or 0.0)
			r13 = (r8 > 0.0)
			r8 = (r13 and 1.0 or 0.0)
			r13 = fma(r15, 0.10144935173037899, 1.1299999952316284)
			r21 = (r7 > 0.0)
			r7 = (r21 and 1.0 or 0.0)
			r21 = fma(r15, 0.10144935173037899, 1.1299999952316284)
			r22 = fma(r15, 0.10144935173037899, 1.1299999952316284)
			r15 = (r12 * 0)
			r12 = (0.0 - r20)
			r20 = (r12 + r8)
			r12 = (r5 * 0)
			r5 = (0.0 - r19)
			r19 = (r5 + r7)
			r7 = A.InitRotateAttr[1]
			r5 = A.InitRotateAttr[2]
			r8 = A.InitRotateAttr[3]
			r23 = fma(r16, (-1), 1)
			r24 = (r3 >= 0.31000000238418579)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(r16, (-1), 1)
			r26 = fma(r16, (-1), 1)
			r27 = (r2 * 0)
			r2 = fma(r15, 2.0, 0)
			r15 = (0.0 - r25)
			r28 = fma(r16, r15, r16)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = fma(r12, 2.0, 0)
			r12 = (r20 * 1)
			r20 = (r14 * 0)
			r14 = fma(r17, r28, r24)
			r24 = (r19 * 0)
			r19 = (0.0 - r3)
			r17 = fma(r25, r19, r25)
			r25 = (r16 * r12)
			r19 = fma(r18, r28, r26)
			r18 = fma(r27, 2.0, 0.2617993950843811)
			r27 = (r12 * r7)
			r12 = (r20 * r8)
			r26 = (r24 * r5)
			r15 = fma(r21, r17, r14)
			r21 = (r2 * r24)
			r24 = (r18 * r20)
			r20 = fma(r27, (-2.0), r7)
			r27 = A.ScaleAttr[3]
			r7 = fma(r12, (-2.0), r8)
			r12 = (r6 + (-0.5))
			r6 = fma(r26, (-2.0), r5)
			r5 = (r9 + (-0.5))
			r9 = fma(r11, r28, r23)
			r11 = (r4 + (-0.5))
			r4 = fma(r12, 6.2831854820251465, r7)
			r7 = fma(r21, (-2.0), r2)
			r2 = fma(r24, (-2.0), r18)
			r18 = fma(r5, 0, r6)
			r5 = fma(r25, (-2.0), r16)
			r16 = fma(r11, 0, r20)
			r20 = fma(r13, r17, r9)
			r13 = fma(r2, r1, r4)
			r4 = fma(r7, r1, r18)
			r18 = A.ScaleAttr[4]
			r7 = fma(r22, r17, r19)
			r22 = A.ScaleAttr[2]
			r17 = fma(r5, r1, r16)
			r16 = (r1 + D[2][4])
			r1 = cos(r13)
			r5 = sin(r13)
			r13 = fma(r3, 1.2000000476837158, r20)
			r20 = sin(r4)
			r19 = fma(r3, 1.2000000476837158, r7)
			r7 = cos(r4)
			r4 = fma(r3, 1.2000000476837158, r15)
			r15 = (r10 * r13)
			K[17] = sin(r17)
			r10 = (r19 * r27)
			r27 = A.LocalVecAttr[1]
			r19 = A.LocalVecAttr[2]
			r13 = A.LocalVecAttr[3]
			r3 = cos(r17)
			K[27] = (r10 * D[3][4])
			r10 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			r9 = (r1 * r20)
			r11 = (r7 * r5)
			r25 = (r1 * r7)
			r6 = (r4 * r22)
			K[29] = (r15 * D[3][2])
			r15 = (r5 * r20)
			r22 = (0.0 - r11)
			K[15] = fma(K[17], r9, r22)
			K[19] = (r6 * D[3][3])
			K[18] = (r3 * r1)
			K[16] = fma(K[17], r15, r25)
			r1 = (r16 * (-0.11247471066569367))
			r6 = exp2(r1)
			r1 = fma((-12.826839130869992), r6, 12.826839130869992)
			r6 = (0.0 - r1)
			r1 = (r16 + r6)
			r6 = (r1 * 13.333335452609928)
			r1 = (r6 * 0)
			r6 = (r1 * 0)
			r22 = (r1 * (-1))
			r4 = (r1 * 0)
			r1 = (r16 * (-0.11247471066569367))
			r16 = exp2(r1)
			r1 = fma(r16, (-13.333335452609928), 13.333335452609928)
			K[21] = (r3 * r5)
			r5 = (r3 * r20)
			r20 = fma(r1, r27, r6)
			K[30] = fma(K[17], r25, r15)
			r15 = fma(r1, r19, r22)
			r22 = (0.0 - r9)
			K[26] = fma(K[17], r11, r22)
			K[28] = (0.0 - r5)
			r5 = fma(r20, r18, r10)
			r20 = fma(r1, r13, r4)
			r4 = fma(r15, r18, r17)
			r17 = (r3 * r7)
			r3 = (r5 * D[4][1])
			r7 = (r5 * D[6][1])
			r15 = (r5 * D[5][1])
			r5 = fma(r20, r18, r2)
			K[22] = (0.0 - r17)
			r17 = fma(r4, D[4][2], r3)
			r3 = fma(r4, D[6][2], r7)
			r7 = fma(r4, D[5][2], r15)
			r4 = fma(r5, D[4][3], r17)
			r17 = fma(r5, D[5][3], r7)
			K[10] = (r4 + D[4][4])
			r4 = fma(r5, D[6][3], r3)
			K[14] = (r17 + D[5][4])
			K[12] = (r4 + D[6][4])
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
			r6 = (K[27] * r7)
			r7 = (K[29] * r8)
			r8 = (K[15] * r6)
			r9 = fma(K[16], r7, r8)
			r8 = (K[18] * r6)
			r10 = (K[19] * r5)
			r5 = fma(r7, K[21], r8)
			r8 = fma(r10, K[28], r9)
			r9 = (K[30] * r6)
			r11 = fma(K[17], r10, r5)
			r5 = (0.0 * r6)
			r6 = (0.0 + r8)
			r8 = fma(K[26], r7, r9)
			r9 = (0.0 + r11)
			r11 = (r6 * K[23])
			r12 = fma(0.0, r7, r5)
			r7 = fma(r10, K[22], r8)
			r8 = fma(r9, K[9], r11)
			r11 = (r6 * K[13])
			r5 = (0.0 + r7)
			r7 = (0.0 - r10)
			r10 = fma(0.0, r7, r12)
			r12 = (r6 * K[8])
			r6 = fma(r9, K[20], r11)
			r11 = fma(r5, K[25], r8)
			r8 = (r10 + 1.0)
			r10 = fma(r9, K[11], r12)
			r9 = fma(r5, K[7], r6)
			r6 = fma(K[10], r8, r11)
			r11 = fma(r5, K[24], r10)
			r5 = fma(K[14], r8, r9)
			r9 = (r6 * W[11][1])
			r10 = (r6 * W[10][1])
			r12 = (r6 * W[9][1])
			r7 = (r6 * W[8][1])
			r6 = fma(K[12], r8, r11)
			r8 = fma(r5, W[11][2], r9)
			r9 = fma(r5, W[10][2], r10)
			r10 = fma(r5, W[9][2], r12)
			r12 = fma(r5, W[8][2], r7)
			r5 = fma(r6, W[11][3], r8)
			r8 = fma(r6, W[10][3], r9)
			r9 = fma(r6, W[9][3], r10)
			r10 = fma(r6, W[8][3], r12)
			r6 = (r5 + W[11][4])
			r5 = (r8 + W[10][4])
			r8 = (r9 + W[9][4])
			r9 = (r10 + W[8][4])
			r2 = r9
			r3 = r8
			r1 = r5
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

