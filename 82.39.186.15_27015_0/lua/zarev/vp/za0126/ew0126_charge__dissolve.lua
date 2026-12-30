-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_charge__dissolve.lua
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
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r6)
			r9 = (r7 > 0.0)
			r7 = sqrt(r8)
			r10 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r11 = mn(0.0, r4)
			r12 = D[10][3]
			if r9 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = (r7 > 0.0)
			r7 = r2
			if r10 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r9) then
				r7 = 0
			end
			K[17] = r7
			r6 = (r11 + (-0.0))
			r11 = clamp(r6, 0.0, 1.0)
			if (not r10) then
				r2 = 0
			end
			K[9] = r2
			if r13 then
				r6 = rsq(r8)
				r12 = r6
			end
			r6 = r12
			if r9 then
				r12 = (r7 * D[8][1])
				K[22] = r12
			else
				K[22] = 0
			end
			if r9 then
				r12 = (r7 * D[9][1])
				K[10] = r12
			else
				K[10] = 0
			end
			if r10 then
				r12 = (r2 * D[8][2])
				r8 = r12
			else
				r8 = 0
			end
			K[8] = r8
			if r10 then
				r8 = (r2 * D[9][2])
				r12 = r8
			else
				r12 = 0
			end
			r8 = (r11 + r5)
			K[18] = r12
			if r9 then
				r9 = (r7 * D[10][1])
				K[17] = r9
			end
			if r10 then
				r9 = (r2 * D[10][2])
				K[9] = r9
			end
			if (not r10) then
				K[18] = 0
			end
			if (not r10) then
				K[8] = 0
			end
			if (not r13) then
				r6 = 0
			end
			K[16] = r6
			if r13 then
				r10 = (r6 * D[8][3])
				K[21] = r10
			else
				K[21] = 0
			end
			if r13 then
				r10 = (r6 * D[9][3])
				K[7] = r10
			else
				K[7] = 0
			end
			if r13 then
				r13 = (r6 * D[10][3])
				K[16] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r10 = (r4 * 2.0)
			r9 = floor(r10)
			r10 = (r13 * 2.0)
			r2 = floor(r10)
			r10 = (r6 * 2.0)
			r7 = floor(r10)
			r10 = (r9 < 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r11 = (r9 > 0.0)
			r9 = (r11 and 1.0 or 0.0)
			r11 = (r2 < 0.0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r2 > 0.0)
			r2 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r12)
			r12 = (r11 + r9)
			r9 = (r7 < 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = fma(r10, (-1), 1)
			r14 = (r7 > 0.0)
			r7 = (r14 and 1.0 or 0.0)
			r14 = fma(r10, (-1), 1)
			r15 = fma(r10, (-1), 1)
			r10 = (0.0 - r5)
			r5 = (r10 + r2)
			r2 = (r3 >= 1)
			r10 = (r2 and 1.0 or 0.0)
			r2 = (r3 >= 0)
			r3 = (r2 and 1.0 or 0.0)
			r2 = (r4 + r13)
			r16 = (r13 + r6)
			r17 = (r4 + r6)
			r18 = (r1 * (-0.32192807338953117))
			r19 = fma(r2, 0.5, (-0.5))
			r2 = fma(r16, 0.5, (-0.5))
			r16 = fma(r3, (-1), 1)
			r20 = fma(r17, 0.5, (-0.5))
			r17 = (0.0 - r11)
			r11 = (r17 + r7)
			r7 = exp2(r18)
			r18 = (r19 * 0)
			r19 = (r2 * 0)
			r2 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = (r20 * 0)
			r20 = (r5 * 1)
			r5 = fma(r18, 2.0, 0)
			r18 = fma(r19, 2.0, 0)
			r19 = fma(r3, (-1), 1)
			r23 = fma(r3, (-1), 1)
			r24 = fma(r22, 2.0, 0)
			r22 = (r12 * 1)
			r12 = (0.0 - r3)
			r25 = fma(r10, r12, r3)
			r3 = fma(r7, (-5.0000002980232416), 5.0000002980232416)
			r7 = A.ScaleAttr[3]
			r12 = (r11 * 1)
			r11 = A.ScaleAttr[2]
			r26 = (r24 * r22)
			r27 = fma(r9, r25, r19)
			r9 = fma(r14, r25, r23)
			r14 = fma(r15, r25, r16)
			r25 = (r5 * r20)
			r15 = (r18 * r12)
			r16 = fma(r26, (-2.0), r24)
			r24 = (r22 * r21)
			r22 = (r20 * r2)
			r20 = (r12 * r17)
			r12 = fma(r10, 0, r27)
			r27 = (r6 + (-0.5))
			r6 = fma(r10, 0, r9)
			r9 = fma(r24, (-2.0), r21)
			r21 = fma(r22, (-2.0), r2)
			r22 = (r4 + (-0.5))
			r4 = fma(r20, (-2.0), r17)
			r17 = (r13 + (-0.5))
			r13 = fma(r27, 6.2831854820251465, r9)
			r27 = fma(r25, (-2.0), r5)
			r25 = fma(r22, 6.2831854820251465, r21)
			r22 = fma(r10, 0, r14)
			r14 = fma(r15, (-2.0), r18)
			r15 = A.ScaleAttr[4]
			r18 = fma(r17, 6.2831854820251465, r4)
			r17 = (r8 * r12)
			r12 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r4 = A.LocalVecAttr[3]
			r10 = fma(r27, r3, r25)
			r25 = fma(r16, r3, r13)
			r16 = (r22 * r7)
			r22 = fma(r14, r3, r18)
			r18 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r7 = (r1 + D[2][4])
			r1 = (r6 * r11)
			K[28] = (r17 * D[3][2])
			K[29] = (r16 * D[3][4])
			r16 = cos(r10)
			r17 = sin(r10)
			r10 = cos(r22)
			r11 = sin(r22)
			K[24] = sin(r25)
			r22 = cos(r25)
			r25 = (r7 * (-0.11247471066569367))
			r6 = exp2(r25)
			r25 = fma((-12.826839130869992), r6, 12.826839130869992)
			r6 = (0.0 - r25)
			r25 = (r7 + r6)
			r6 = (r25 * 13.333335452609928)
			r25 = (r6 * 0)
			r6 = (r25 * 0)
			r13 = (r25 * (-1))
			r27 = (r25 * 0)
			r25 = (r7 * (-0.11247471066569367))
			r7 = exp2(r25)
			r25 = fma(r7, (-13.333335452609928), 13.333335452609928)
			K[25] = (r22 * r10)
			K[20] = (r1 * D[3][3])
			r1 = (r17 * r11)
			r7 = (r16 * r10)
			K[19] = (r22 * r16)
			r21 = fma(r25, r12, r6)
			r12 = (r16 * r11)
			r16 = (r22 * r11)
			r11 = (r17 * r10)
			K[27] = fma(K[24], r7, r1)
			K[26] = (r22 * r17)
			r22 = fma(r25, r8, r13)
			K[11] = (0.0 - r16)
			r16 = fma(r25, r4, r27)
			r4 = fma(r21, r15, r18)
			r18 = (0.0 - r11)
			r21 = fma(K[24], r12, r18)
			r18 = (0.0 - r12)
			K[23] = fma(K[24], r11, r18)
			r11 = fma(r22, r15, r3)
			K[12] = (0.0 - r21)
			r21 = fma(K[24], r1, r7)
			r1 = (r4 * D[4][1])
			r7 = fma(r16, r15, r14)
			r15 = (r4 * D[6][1])
			K[30] = (0.0 - r21)
			r21 = fma(r11, D[4][2], r1)
			r1 = (r4 * D[5][1])
			r4 = fma(r7, D[4][3], r21)
			r21 = fma(r11, D[5][2], r1)
			K[13] = (r4 + D[4][4])
			r4 = fma(r11, D[6][2], r15)
			r11 = fma(r7, D[5][3], r21)
			r21 = fma(r7, D[6][3], r4)
			K[15] = (r11 + D[5][4])
			K[14] = (r21 + D[6][4])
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
			r8 = fma(0.5, (-0.10000000149011612), r5)
			r5 = (K[29] * r7)
			r7 = fma(0.5, 0, r6)
			r6 = (K[28] * r8)
			r8 = (0.0 - r5)
			r9 = (K[24] * r8)
			r8 = fma(K[25], r6, r9)
			r9 = (K[20] * r7)
			r7 = (r5 * K[19])
			r10 = fma(r9, K[11], r8)
			r8 = fma(r6, K[27], r7)
			r7 = (0.0 + r10)
			r10 = (r5 * K[26])
			r11 = (0.0 * r5)
			r5 = fma(r9, K[12], r8)
			r8 = (r7 * K[22])
			r12 = fma(r6, K[23], r10)
			r10 = (0.0 + r5)
			r5 = fma(0.0, r6, r11)
			r11 = fma(r9, K[30], r12)
			r12 = fma(r10, K[8], r8)
			r8 = (r7 * K[10])
			r6 = (0.0 - r9)
			r9 = fma(0.0, r6, r5)
			r6 = (0.0 + r11)
			r11 = (r7 * K[17])
			r7 = fma(r10, K[18], r8)
			r8 = (r9 + 1.0)
			r9 = fma(r6, K[21], r12)
			r12 = fma(r10, K[9], r11)
			r10 = fma(r6, K[7], r7)
			r7 = fma(K[13], r8, r9)
			r9 = fma(r6, K[16], r12)
			r6 = (r7 * W[11][1])
			r12 = (r7 * W[10][1])
			r11 = (r7 * W[9][1])
			r5 = fma(K[15], r8, r10)
			r10 = (r7 * W[8][1])
			r7 = fma(K[14], r8, r9)
			r9 = fma(r5, W[11][2], r6)
			r6 = fma(r5, W[10][2], r12)
			r12 = fma(r5, W[9][2], r11)
			r11 = fma(r5, W[8][2], r10)
			r10 = fma(r7, W[11][3], r9)
			r9 = fma(r7, W[10][3], r6)
			r6 = fma(r7, W[9][3], r12)
			r12 = fma(r7, W[8][3], r11)
			r7 = (r10 + W[11][4])
			r10 = (r9 + W[10][4])
			r9 = (r6 + W[9][4])
			r6 = (r12 + W[8][4])
			r3 = r6
			r2 = r9
			r1 = r10
			r4 = r7
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

