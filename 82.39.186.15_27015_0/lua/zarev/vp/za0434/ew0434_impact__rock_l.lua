-- oink.industries
-- lua source: lua/zarev/vp/za0434/ew0434_impact__rock_l.lua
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = (D[9][1] * D[9][1])
			r5 = A.RandomAttr[3]
			r6 = (D[8][1] * D[8][1])
			r7 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[8][2], D[8][2], r6)
			r6 = (D[10][1] * D[10][1])
			r8 = fma(D[10][2], D[10][2], r6)
			r6 = (r2 + r3)
			r9 = (r3 + r5)
			r10 = (r2 + r5)
			r11 = fma(r6, 0.5, (-0.5))
			r6 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = A.ScaleAttr[1]
			r12 = A.ScaleAttr[2]
			r13 = A.ScaleAttr[3]
			r14 = fma(D[8][3], D[8][3], r4)
			r4 = (r3 * 2.0)
			r15 = floor(r4)
			r4 = (r12 * 1)
			r12 = (r5 * 2.0)
			r16 = fma(D[9][3], D[9][3], r7)
			r7 = floor(r12)
			r12 = (r13 * 1)
			K[26] = (r4 * D[3][3])
			r4 = fma(D[10][3], D[10][3], r8)
			r8 = (r11 * 0)
			r11 = (r15 < 0.0)
			r13 = (r11 and 1.0 or 0.0)
			K[17] = (r12 * D[3][4])
			r12 = (r15 > 0.0)
			r15 = (r12 and 1.0 or 0.0)
			r12 = (r6 * 0)
			r6 = (0.0 - r13)
			r13 = (r6 + r15)
			r15 = mn(0.0, r2)
			r6 = (r2 * 2.0)
			r11 = (r9 * 0)
			r9 = floor(r6)
			r6 = r4
			r17 = r14
			r18 = (r15 + (-0.0))
			r15 = clamp(r18, 0.0, 1.0)
			r18 = (r7 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = (r7 > 0.0)
			r7 = (r18 and 1.0 or 0.0)
			r18 = (r15 + r10)
			r15 = fma(r8, 2.0, 0.10471975803375244)
			r8 = sqrt(r14)
			r10 = sqrt(r16)
			r20 = (0.0 - r19)
			r19 = (r20 + r7)
			r7 = (r9 < 0.0)
			r20 = (r7 and 1.0 or 0.0)
			r7 = (r9 > 0.0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = fma(r12, 2.0, 0.10471975803375244)
			r12 = fma(r11, 2.0, 0.10471975803375244)
			r11 = sqrt(r4)
			r21 = (0.0 - r20)
			r20 = (r21 + r9)
			r9 = (r8 > 0.0)
			r8 = (r18 * 1)
			r18 = (r10 > 0.0)
			r10 = (r11 > 0.0)
			r11 = (r13 * 1)
			K[12] = (r8 * D[3][2])
			r8 = (r19 * 1)
			r19 = (r20 * 1)
			r20 = A.InitRotateAttr[1]
			r13 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = (r15 * r11)
			r23 = (r7 * r8)
			r24 = fma(r22, (-2.0), r15)
			r15 = (r12 * r19)
			r22 = fma(r23, (-2.0), r7)
			r7 = (r1 + D[2][4])
			r23 = fma(r15, (-2.0), r12)
			r12 = (r8 * r13)
			r8 = (r11 * r20)
			r11 = fma(r12, (-2.0), r13)
			r13 = fma(r8, (-2.0), r20)
			r20 = (r19 * r21)
			r19 = fma(r20, (-2.0), r21)
			r20 = (r3 + (-0.5))
			r3 = r20
			r21 = ((-0.043943305035189187) * r7)
			r8 = exp2(r21)
			r21 = fma((-32.830826421560914), r8, 32.830826421560914)
			r8 = (0.0 - r21)
			r21 = (r8 + r7)
			r8 = (r21 * 33.33336512250753)
			r21 = (r8 * 0.0080000003799796104)
			r8 = (r21 * 0)
			r12 = (r21 * (-1))
			r15 = (r21 * 0)
			r21 = ((-0.043943305035189187) * r7)
			r7 = exp2(r21)
			r21 = fma(r7, (-33.33336512250753), 33.33336512250753)
			r7 = fma(r20, 6.2831854820251465, r11)
			r20 = r7
			if r9 then
				r11 = rsq(r14)
				r14 = r11
			else
				r14 = 0
			end
			r11 = (r2 + (-0.5))
			r2 = r14
			if r18 then
				r25 = rsq(r16)
				r3 = r25
			end
			r25 = (r5 + (-0.5))
			r5 = r25
			r16 = r3
			if r10 then
				r26 = rsq(r4)
				r6 = r26
			end
			r26 = fma(r11, 6.2831854820251465, r13)
			r13 = fma(r25, 6.2831854820251465, r19)
			r19 = fma(r22, r1, r7)
			if r9 then
				r7 = (r14 * D[9][1])
				r17 = r7
			end
			K[32] = r17
			if r18 then
				r17 = (r3 * D[9][2])
				r7 = r17
			else
				r7 = 0
			end
			K[8] = r7
			if r10 then
				r7 = (r6 * D[9][3])
				r20 = r7
			end
			K[11] = r20
			if (not r9) then
				K[32] = 0
			end
			if (not r18) then
				K[8] = 0
			end
			if (not r10) then
				K[11] = 0
			end
			if r9 then
				r20 = (r14 * D[8][1])
				r5 = r20
			end
			K[23] = r5
			if r18 then
				r5 = (r3 * D[8][2])
				r20 = r5
			else
				r20 = 0
			end
			K[29] = r20
			if r10 then
				r20 = (r6 * D[8][3])
				r5 = r20
			else
				r5 = 0
			end
			K[22] = r5
			if (not r9) then
				K[23] = 0
			end
			if (not r18) then
				K[29] = 0
			end
			if (not r10) then
				K[22] = 0
			end
			r5 = (r12 * K[8])
			r20 = (r12 * K[11])
			r7 = (r12 * K[32])
			r12 = fma(r24, r1, r26)
			r24 = fma(r23, r1, r13)
			r13 = fma(r8, K[29], r5)
			r5 = fma(r8, K[22], r20)
			r20 = fma(r8, K[23], r7)
			if r9 then
				r7 = (r14 * D[10][1])
				r2 = r7
			end
			K[31] = r2
			if r18 then
				r2 = (r3 * D[10][2])
				r16 = r2
			end
			K[28] = r16
			if r10 then
				r16 = (r6 * D[10][3])
				r6 = r16
			else
				r6 = 0
			end
			K[24] = r6
			if (not r9) then
				K[31] = 0
			end
			if (not r18) then
				K[28] = 0
			end
			if (not r10) then
				K[24] = 0
			end
			r10 = fma(r15, K[31], r20)
			r20 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r6 = fma(r15, K[28], r13)
			r13 = fma(r15, K[24], r5)
			r15 = fma(r21, r20, r10)
			r20 = A.ScaleAttr[4]
			r10 = fma(r21, r18, r6)
			r18 = fma(r21, r9, r13)
			r13 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r6 = sin(r12)
			r5 = cos(r12)
			r12 = cos(r24)
			r16 = sin(r24)
			r24 = sin(r19)
			r2 = cos(r19)
			K[30] = (r12 * r6)
			K[27] = (r12 * r5)
			r19 = (r24 * r6)
			K[25] = (r12 * r24)
			r3 = (r5 * r24)
			r24 = (r6 * r2)
			r6 = (r5 * r2)
			K[34] = (r12 * r2)
			r2 = fma(r10, r20, r9)
			r9 = fma(r18, r20, r21)
			K[20] = (0.0 - r16)
			r18 = fma(r15, r20, r13)
			K[15] = fma(r16, r6, r19)
			r15 = (0.0 - r3)
			K[13] = fma(r16, r24, r15)
			r15 = (0.0 - r24)
			K[7] = fma(r16, r3, r15)
			K[33] = fma(r16, r19, r6)
			r16 = (r18 * D[6][1])
			r19 = (r18 * D[4][1])
			r6 = (r18 * D[5][1])
			r18 = fma(r2, D[5][2], r6)
			r6 = fma(r2, D[6][2], r16)
			r16 = fma(r2, D[4][2], r19)
			r19 = fma(r9, D[6][3], r6)
			r6 = fma(r9, D[4][3], r16)
			r16 = fma(r9, D[5][3], r18)
			K[21] = (r6 + D[4][4])
			r6 = (0.0 - W[17][1])
			r18 = (K[21] + r6)
			r6 = (r18 * r18)
			K[18] = (r16 + D[5][4])
			K[19] = (r19 + D[6][4])
			r19 = (0.0 - W[17][2])
			r16 = (K[18] + r19)
			r19 = fma(r16, r16, r6)
			r6 = (0.0 - W[17][3])
			r16 = (K[19] + r6)
			r6 = fma(r16, r16, r19)
			r16 = sqrt(r6)
			r6 = mn(r16, 2)
			K[16] = (0.0 - K[21])
			K[10] = (r6 * 0.5)
			K[14] = (0.0 - K[18])
			K[9] = (0.0 - K[19])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[26] * r8)
			r8 = (K[17] * r7)
			r7 = (K[12] * r6)
			r6 = (r5 * K[20])
			r9 = fma(r7, K[34], r6)
			r6 = (r5 * K[27])
			r10 = (r5 * K[30])
			r11 = (0.0 * r5)
			r5 = fma(r7, K[15], r6)
			r6 = fma(r7, K[13], r10)
			r10 = fma(0.0, r7, r11)
			r11 = fma(K[25], r8, r9)
			r9 = fma(0.0, r8, r10)
			r10 = fma(K[7], r8, r5)
			r5 = fma(K[33], r8, r6)
			r6 = (0.0 + r11)
			r11 = (r6 * K[31])
			r8 = (r6 * K[32])
			r7 = (r6 * K[23])
			r6 = (0.0 + r10)
			r10 = fma(r6, K[28], r11)
			r11 = fma(r6, K[8], r8)
			r8 = fma(r6, K[29], r7)
			r7 = (0.0 + r5)
			r5 = fma(r7, K[24], r10)
			r10 = fma(r7, K[11], r11)
			r11 = fma(r7, K[22], r8)
			r7 = (r9 + 1.0)
			r9 = fma(K[21], r7, r11)
			r11 = fma(K[19], r7, r5)
			r5 = fma(K[18], r7, r10)
			r10 = (K[16] + r9)
			r9 = (K[14] + r5)
			r5 = fma(K[10], r10, K[21])
			r10 = (r5 * W[11][1])
			r7 = (r5 * W[10][1])
			r8 = (r5 * W[8][1])
			r6 = (K[9] + r11)
			r11 = fma(K[10], r9, K[18])
			r9 = (r5 * W[9][1])
			r5 = fma(K[10], r6, K[19])
			r6 = fma(r11, W[11][2], r10)
			r10 = fma(r11, W[10][2], r7)
			r7 = fma(r11, W[8][2], r8)
			r8 = fma(r11, W[9][2], r9)
			r9 = fma(r5, W[11][3], r6)
			r6 = fma(r5, W[10][3], r10)
			r10 = fma(r5, W[8][3], r7)
			r7 = fma(r5, W[9][3], r8)
			r5 = (r9 + W[11][4])
			r9 = (r6 + W[10][4])
			r6 = (r10 + W[8][4])
			r10 = (r7 + W[9][4])
			r4 = r6
			r2 = r10
			r1 = r9
			r3 = r5
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

