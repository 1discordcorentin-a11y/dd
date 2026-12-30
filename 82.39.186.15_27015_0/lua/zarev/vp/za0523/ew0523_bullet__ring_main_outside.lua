-- oink.industries
-- lua source: lua/zarev/vp/za0523/ew0523_bullet__ring_main_outside.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
			K[26] = r2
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
				K[12] = r5
			else
				K[12] = 0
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
				K[26] = r11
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
			K[16] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[25] = r12
			else
				K[25] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[16] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r4 + r9)
			r2 = (r9 * 2.0)
			r13 = (r11 > 0.0)
			r5 = (r13 and 1.0 or 0.0)
			r13 = (r9 + r6)
			r7 = (r4 + r6)
			r8 = fma(r12, 0.5, (-0.5))
			r12 = fma(r13, 0.5, (-0.5))
			r13 = fma(r7, 0.5, (-0.5))
			r7 = (r6 * 2.0)
			r14 = floor(r7)
			r7 = floor(r2)
			r2 = (r12 * 0)
			r12 = (r13 * 0)
			r13 = (r11 < 0.0)
			r11 = (r13 and 1.0 or 0.0)
			r13 = (r7 < 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = (r7 > 0.0)
			r7 = (r13 and 1.0 or 0.0)
			r13 = (r3 + 0)
			r16 = (r14 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r11)
			r11 = (r16 + r5)
			r5 = (r14 > 0.0)
			r14 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r15)
			r15 = (r5 + r7)
			r5 = fma(r13, 0, 1)
			r7 = (0.0 - r17)
			r17 = (r7 + r14)
			r7 = fma(r13, 0.20000004768371582, 0.89999997615814209)
			r14 = fma(r13, 0.20000004768371582, 0.89999997615814209)
			r13 = (r15 * 0)
			r15 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r19 = (r11 * 0)
			r11 = (r3 >= 1)
			r20 = (r11 and 1.0 or 0.0)
			r11 = (r17 * 0)
			r17 = (r3 >= 0)
			r3 = (r17 and 1.0 or 0.0)
			r17 = fma(r3, (-1), 1)
			r21 = fma(r3, (-0.89999997615814209), 0.89999997615814209)
			r22 = fma(r3, (-0.89999997615814209), 0.89999997615814209)
			r23 = (r8 * 0)
			r8 = (0.0 - r3)
			r24 = fma(r20, r8, r3)
			r8 = fma(r2, 2.0, 0)
			r2 = fma(r23, 2.0, 0)
			r23 = fma(r12, 2.0, 0)
			r12 = (r11 * r16)
			r3 = (r13 * r15)
			r25 = (r19 * r18)
			r26 = fma(r7, r24, r21)
			r7 = fma(r5, r24, r17)
			r17 = (r2 * r13)
			r13 = fma(r12, (-2.0), r16)
			r16 = fma(r3, (-2.0), r15)
			r15 = A.ScaleAttr[3]
			r3 = fma(r25, (-2.0), r18)
			r25 = (r23 * r19)
			r19 = (r6 + (-0.5))
			r6 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = (r8 * r11)
			r11 = fma(r17, (-2.0), r2)
			r2 = fma(r25, (-2.0), r23)
			r23 = fma(r19, 0, r3)
			r19 = fma(r6, 0, r16)
			r16 = fma(r4, 6.2831854820251465, r13)
			r4 = A.ScaleAttr[2]
			r13 = fma(r20, 1.1000000238418579, r26)
			r26 = fma(r9, (-2.0), r8)
			r8 = fma(r2, r1, r23)
			r23 = fma(r11, r1, r19)
			r11 = fma(r14, r24, r22)
			r24 = (r10 * r13)
			r13 = fma(r26, r1, r16)
			r26 = fma(r20, 1, r7)
			r7 = A.ScaleAttr[4]
			r16 = (r1 + D[2][4])
			r1 = sin(r8)
			r10 = cos(r8)
			r8 = fma(r20, 1.1000000238418579, r11)
			r11 = sin(r23)
			r20 = cos(r23)
			K[13] = (r24 * D[3][2])
			K[14] = sin(r13)
			r24 = (r8 * r15)
			r15 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r14 = cos(r13)
			r13 = (r26 * r4)
			r4 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			K[21] = (r24 * D[3][4])
			r24 = (r10 * r11)
			r19 = (r1 * r20)
			r2 = (r1 * r11)
			r9 = (r20 * r10)
			K[11] = (r13 * D[3][3])
			r13 = (0.0 - r19)
			K[19] = fma(K[14], r24, r13)
			K[18] = (r14 * r10)
			K[17] = fma(K[14], r2, r9)
			r10 = ((-0.014499555797527194) * r16)
			r13 = exp2(r10)
			r10 = fma((-99.499256401085219), r13, 99.499256401085219)
			r13 = (0.0 - r10)
			r10 = (r13 + r16)
			r13 = (r10 * 100.00009536752259)
			r10 = (r13 * 0)
			r13 = (r10 * 0)
			r6 = (r10 * (-1))
			r3 = (r10 * 0)
			r10 = ((-0.014499555797527194) * r16)
			r16 = exp2(r10)
			r10 = fma(r16, (-100.00009536752259), 100.00009536752259)
			K[7] = (r14 * r1)
			r1 = fma(K[14], r9, r2)
			r9 = fma(r10, r15, r13)
			K[28] = (r14 * r11)
			r11 = (0.0 - r24)
			r24 = fma(K[14], r19, r11)
			r19 = fma(r10, r23, r3)
			K[10] = (0.0 - r1)
			r1 = fma(r10, r8, r6)
			r6 = fma(r9, r7, r4)
			K[29] = (0.0 - r24)
			r24 = fma(r1, r7, r26)
			r26 = (r14 * r20)
			r20 = (r6 * D[4][1])
			r14 = (r6 * D[6][1])
			r1 = (r6 * D[5][1])
			r6 = fma(r19, r7, r22)
			K[30] = (0.0 - r26)
			r26 = fma(r24, D[4][2], r20)
			r20 = fma(r24, D[5][2], r1)
			r1 = fma(r6, D[4][3], r26)
			r26 = fma(r24, D[6][2], r14)
			r24 = fma(r6, D[5][3], r20)
			K[24] = (r1 + D[4][4])
			r1 = fma(r6, D[6][3], r26)
			K[15] = (r24 + D[5][4])
			K[23] = (r1 + D[6][4])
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 1, r6)
			r6 = (K[13] * r8)
			r8 = (K[21] * r7)
			r7 = (r8 * K[19])
			r9 = (r8 * K[17])
			r10 = (K[11] * r5)
			r5 = fma(r6, K[18], r7)
			r7 = fma(r6, K[7], r9)
			r9 = fma(r10, K[10], r5)
			r5 = (r8 * K[28])
			r11 = fma(r10, K[29], r7)
			r7 = (0.0 * r8)
			r8 = (0.0 + r9)
			r9 = (0.0 - r6)
			r12 = fma(K[14], r9, r5)
			r9 = (0.0 + r11)
			r11 = (r8 * K[22])
			r5 = fma(0.0, r6, r7)
			r7 = fma(r10, K[30], r12)
			r12 = (r8 * K[12])
			r6 = fma(r9, K[9], r11)
			r11 = (0.0 - r10)
			r10 = fma(0.0, r11, r5)
			r11 = (0.0 + r7)
			r7 = (r8 * K[8])
			r8 = fma(r9, K[20], r12)
			r12 = fma(r11, K[27], r6)
			r6 = (r10 + 1.0)
			r10 = fma(r9, K[26], r7)
			r9 = fma(r11, K[25], r8)
			r8 = fma(K[24], r6, r12)
			r12 = fma(r11, K[16], r10)
			r11 = fma(K[15], r6, r9)
			r9 = (r8 * W[0][1])
			r10 = (r8 * W[1][1])
			r7 = fma(K[23], r6, r12)
			r6 = (r8 * W[2][1])
			r12 = fma(r11, W[0][2], r9)
			r9 = fma(r11, W[1][2], r10)
			r10 = (r8 * W[3][1])
			r5 = (r8 * W[9][1])
			r13 = (r8 * W[8][1])
			r14 = fma(r11, W[2][2], r6)
			r6 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r9)
			r9 = fma(r11, W[3][2], r10)
			r10 = fma(r11, W[9][2], r5)
			r5 = fma(r11, W[8][2], r13)
			r13 = fma(r7, W[2][3], r14)
			r14 = (r6 + W[0][4])
			r6 = (r12 + W[1][4])
			r12 = fma(r7, W[3][3], r9)
			r9 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[8][3], r5)
			r5 = (r13 + W[2][4])
			r13 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r12 + W[3][4])
			r12 = (r9 + W[9][4])
			r9 = (r10 + W[8][4])
			r4 = r12
			r12 = (r5 + 0.10000000149011612)
			r3 = r9
			r9 = fma(r6, W[7][2], r13)
			r13 = fma(r6, W[6][2], r15)
			r6 = (r8 * W[11][1])
			r8 = fma(r12, W[7][3], r9)
			r9 = fma(r12, W[6][3], r13)
			r12 = fma(r11, W[11][2], r6)
			r11 = fma(r14, W[7][4], r8)
			r8 = fma(r14, W[6][4], r9)
			r9 = (1.0 / r11)
			r11 = fma(r7, W[11][3], r12)
			r12 = (r11 + W[11][4])
			r2 = r12
			r11 = (r8 * r9)
			r9 = (r11 * r12)
			r1 = r9
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

