-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_end__gas.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r4 = sqrt(r6)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r11 = (r4 > 0.0)
			r4 = (r5 > 0.0)
			r5 = D[10][3]
			if r10 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = r2
			if (not r10) then
				r12 = 0
			end
			K[8] = r12
			if r11 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r11) then
				r2 = 0
			end
			K[11] = r2
			if r4 then
				r6 = rsq(r9)
				r9 = r6
			else
				r9 = 0
			end
			r6 = r9
			if r10 then
				r9 = (r12 * D[8][1])
				K[13] = r9
			else
				K[13] = 0
			end
			if r10 then
				r9 = (r12 * D[9][1])
				K[14] = r9
			else
				K[14] = 0
			end
			if r11 then
				r9 = (r2 * D[8][2])
				r13 = r9
			else
				r13 = 0
			end
			K[19] = r13
			if r11 then
				r13 = (r2 * D[9][2])
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r8 + r7)
			K[21] = r9
			if r10 then
				r10 = (r12 * D[10][1])
				K[8] = r10
			end
			if r11 then
				r10 = (r2 * D[10][2])
				K[11] = r10
			end
			if (not r11) then
				K[21] = 0
			end
			if (not r11) then
				K[19] = 0
			end
			if (not r4) then
				r6 = 0
			end
			K[15] = r6
			if (not r4) then
				r5 = 0
			end
			K[9] = r5
			if r4 then
				r5 = (r6 * D[8][3])
				K[9] = r5
			end
			if r4 then
				r5 = (r6 * D[9][3])
				K[7] = r5
			else
				K[7] = 0
			end
			if r4 then
				r4 = (r6 * D[10][3])
				K[15] = r4
			end
			r4 = (1.0 / r3)
			r3 = (r1 * r4)
			r4 = A.ScaleAttr[2]
			r6 = (r3 + 0)
			r5 = (r3 >= 0.17000000178813934)
			r11 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.17000000178813934))
			r10 = fma(r6, 5.8823528793031379, 0)
			r2 = fma(r6, 5.8823528793031379, 0)
			r12 = fma(r6, 5.8823528793031379, 0)
			r6 = (r3 >= 0)
			r9 = (r6 and 1.0 or 0.0)
			r6 = (r3 >= 0.40000000596046448)
			r8 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r11)
			r7 = fma(r9, r6, r9)
			r6 = fma(r9, 0, 0)
			r14 = fma(r9, 0, 0)
			r15 = fma(r9, 0, 0)
			r9 = fma(r5, 1.5652174251066031, 1)
			r16 = A.ScaleAttr[4]
			r17 = fma(r5, 1.5652174251066031, 1)
			r18 = fma(r5, 1.5652174251066031, 1)
			r5 = fma(r10, r7, r6)
			r10 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r20 = fma(r2, r7, r14)
			r14 = (0.0 - r8)
			r2 = fma(r11, r14, r11)
			r14 = A.ScaleAttr[3]
			r11 = (r3 + (-0.40000000596046448))
			r21 = fma(r12, r7, r15)
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r22 = (r1 + D[2][4])
			r1 = fma(r9, r2, r5)
			r9 = fma(0.23333331180943362, r11, 1.3600000143051147)
			r5 = fma(0.23333331180943362, r11, 1.3600000143051147)
			r23 = fma(0.23333331180943362, r11, 1.3600000143051147)
			r11 = (0.0 - r3)
			r24 = fma(r8, r11, r8)
			r8 = (r22 * r22)
			r11 = fma(r17, r2, r20)
			r20 = fma(r18, r2, r21)
			r2 = fma(r9, r24, r1)
			r9 = (r8 * 0)
			r8 = fma(r5, r24, r11)
			r11 = fma(r23, r24, r20)
			r23 = fma(r3, 1.5, r2)
			r2 = (r9 * 0.5)
			r24 = (r2 * (-1))
			r2 = (r9 * 0.5)
			r20 = (r2 * 0)
			r2 = (r9 * 0.5)
			r9 = (r2 * 0)
			r2 = fma(r3, 1.5, r8)
			r8 = fma(r3, 1.5, r11)
			r11 = fma(r22, r10, r9)
			r9 = (r13 * r23)
			r13 = fma(r22, r6, r24)
			r6 = (r2 * r4)
			r4 = (r8 * r14)
			r14 = fma(r11, r16, r12)
			K[18] = (r9 * D[3][2])
			r9 = fma(r22, r19, r20)
			r19 = fma(r13, r16, r15)
			K[17] = (r6 * D[3][3])
			r6 = (r14 * D[4][1])
			K[20] = (r4 * D[3][4])
			r4 = (r14 * D[5][1])
			r15 = fma(r9, r16, r7)
			r7 = fma(r19, D[4][2], r6)
			r6 = (r14 * D[6][1])
			r14 = fma(r19, D[5][2], r4)
			r4 = fma(r15, D[4][3], r7)
			r7 = fma(r19, D[6][2], r6)
			r6 = fma(r15, D[5][3], r14)
			K[12] = (r4 + D[4][4])
			r4 = fma(r15, D[6][3], r7)
			K[10] = (r6 + D[5][4])
			K[16] = (r4 + D[6][4])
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[18] * r8)
			r8 = (K[17] * r5)
			r5 = (r6 * K[13])
			r9 = (K[20] * r7)
			r7 = (r6 * K[14])
			r10 = fma(r8, K[19], r5)
			r5 = (r6 * K[8])
			r6 = fma(r8, K[21], r7)
			r7 = fma(r9, K[9], r10)
			r10 = fma(r8, K[11], r5)
			r5 = fma(r9, K[7], r6)
			r6 = (K[12] + r7)
			r7 = fma(r9, K[15], r10)
			r10 = (K[10] + r5)
			r5 = (r6 * W[0][1])
			r9 = (r6 * W[1][1])
			r8 = (K[16] + r7)
			r7 = (r6 * W[2][1])
			r11 = fma(r10, W[0][2], r5)
			r5 = fma(r10, W[1][2], r9)
			r9 = (r6 * W[3][1])
			r12 = fma(r10, W[2][2], r7)
			r7 = fma(r8, W[0][3], r11)
			r11 = fma(r8, W[1][3], r5)
			r5 = fma(r10, W[3][2], r9)
			r9 = fma(r8, W[2][3], r12)
			r12 = (r7 + W[0][4])
			r7 = (r11 + W[1][4])
			r11 = (r9 + W[2][4])
			r9 = fma(r8, W[3][3], r5)
			r5 = (r6 * W[9][1])
			r13 = (r12 * W[7][1])
			r14 = (r12 * W[6][1])
			r12 = (r11 + (-0.20000000298023224))
			r11 = (r9 + W[3][4])
			r9 = fma(r7, W[7][2], r13)
			r13 = fma(r7, W[6][2], r14)
			r14 = (r6 * W[8][1])
			r7 = fma(r10, W[9][2], r5)
			r5 = (r6 * W[11][1])
			r6 = fma(r12, W[7][3], r9)
			r9 = fma(r12, W[6][3], r13)
			r12 = fma(r10, W[8][2], r14)
			r14 = fma(r8, W[9][3], r7)
			r7 = fma(r10, W[11][2], r5)
			r10 = fma(r11, W[7][4], r6)
			r6 = (1.0 / r10)
			r10 = fma(r8, W[8][3], r12)
			r12 = (r14 + W[9][4])
			r14 = fma(r11, W[6][4], r9)
			r11 = fma(r8, W[11][3], r7)
			r7 = (r10 + W[8][4])
			r10 = (r11 + W[11][4])
			r11 = (r14 * r6)
			r14 = (r11 * r10)
			r3 = r7
			r2 = r12
			r1 = r14
			r4 = r10
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

